import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/currency/currency_amount.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../../../subscription/view/widgets/package_card.dart';
import '../../../pedigrees/model/pedigree_report_template.dart';
import '../../../pedigrees/view/pages/pedigree_template_preview_page.dart';
import '../../model/add_on_model.dart';
import '../../model/duration_plan_model.dart';
import '../../model/pedigree_tier_model.dart';
import '../../viewmodel/subscription_builder_bloc.dart';
import '../../viewmodel/subscription_builder_event.dart';
import '../../viewmodel/subscription_builder_state.dart';
import '../widgets/add_on_toggle_tile.dart';
import 'subscription_invoice_page.dart';

/// Entry point of the "build-your-own" pedigree subscription flow: a 4-step
/// wizard (duration → pedigree tier → templates → add-ons) with a live
/// running total, ending on [SubscriptionInvoicePage] which shares the same
/// bloc instance.
class SubscriptionBuilderPage extends StatelessWidget {
  const SubscriptionBuilderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SubscriptionBuilderBloc(
        datasource: sl(),
        pedigreesRepository: sl(),
      )..add(BuilderLoadRequested()),
      child: const _SubscriptionBuilderView(),
    );
  }
}

class _SubscriptionBuilderView extends StatefulWidget {
  const _SubscriptionBuilderView();

  @override
  State<_SubscriptionBuilderView> createState() =>
      _SubscriptionBuilderViewState();
}

class _SubscriptionBuilderViewState extends State<_SubscriptionBuilderView> {
  final _pageController = PageController();
  int _step = 0;

  static const int _stepCount = 4;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  ({IconData icon, Color color, Color light}) _style(int index) {
    const styles = [
      (
        icon: Icons.calendar_month_rounded,
        color: AppColors.blue,
        light: AppColors.blueLight,
      ),
      (
        icon: Icons.workspace_premium_rounded,
        color: AppColors.primary,
        light: AppColors.primaryLight,
      ),
      (
        icon: Icons.emoji_events_rounded,
        color: AppColors.orange,
        light: AppColors.orangeLight,
      ),
      (
        icon: Icons.picture_as_pdf_rounded,
        color: AppColors.blue,
        light: AppColors.blueLight,
      ),
    ];
    return styles[index % styles.length];
  }

  String _periodStr(AppLocalizations l, int days) {
    if (days == 30) return l.shhr2;
    if (days == 60) return l.shhran;
    if (days % 30 == 0) return l.ashhr(days ~/ 30);
    return l.ywm3(days);
  }

  List<String> _durationFeatures(AppLocalizations l, DurationPlanModel plan) {
    final lines = <String>[];
    if (plan.isTrial) {
      lines.add(
        localizedText(ar: 'فترة تجريبية مجانية', en: 'Free trial period'),
      );
    }
    lines.add(
      localizedText(
        ar: 'مدة الاشتراك: ${_periodStr(l, plan.durationDays)}',
        en: 'Subscription length: ${_periodStr(l, plan.durationDays)}',
      ),
    );
    return lines;
  }

  List<String> _tierFeatures(PedigreeTierModel tier) {
    return [
      tier.isTemplateUnlimited
          ? localizedText(
              ar: 'عدد غير محدود من القوالب',
              en: 'Unlimited templates',
            )
          : (tier.templateLimit ?? 0) == 0
          ? localizedText(ar: 'بدون قوالب', en: 'No templates')
          : localizedText(
              ar: 'حتى ${tier.templateLimit ?? 0} قوالب',
              en: 'Up to ${tier.templateLimit ?? 0} templates',
            ),
      tier.isBirdUnlimited
          ? localizedText(
              ar: 'عدد غير محدود من الطيور',
              en: 'Unlimited birds',
            )
          : localizedText(
              ar: 'حتى ${tier.birdQuota ?? 0} طيور (يدوي أو سحب ذكي)',
              en: 'Up to ${tier.birdQuota ?? 0} birds (manual or smart-scan)',
            ),
      localizedText(
        ar: '${tier.smartDrawQuota} شهادة سحب ذكي',
        en: '${tier.smartDrawQuota} smart-draw certificates',
      ),
    ];
  }

  IconData _addonIcon(String code) => switch (code) {
    AddOnCodes.aiScan => Icons.document_scanner_outlined,
    AddOnCodes.cloudBackup => Icons.cloud_upload_outlined,
    AddOnCodes.export => Icons.file_download_outlined,
    AddOnCodes.medicationLog => Icons.medication_outlined,
    _ => Icons.extension_outlined,
  };

  bool _canProceed(SubscriptionBuilderState state) {
    if (_step == 0) return state.canProceedFromDuration;
    if (_step == 1) return state.canProceedFromTier;
    if (_step == 2) return state.canProceedFromTemplates;
    return true;
  }

  void _goTo(int step) {
    setState(() => _step = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  void _onNext(BuildContext context, SubscriptionBuilderState state) {
    if (!_canProceed(state)) return;
    if (_step < _stepCount - 1) {
      _goTo(_step + 1);
      return;
    }
    final bloc = context.read<SubscriptionBuilderBloc>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: const SubscriptionInvoicePage(),
        ),
      ),
    );
  }

  void _onBack(BuildContext context) {
    if (_step == 0) {
      Navigator.of(context).maybePop();
      return;
    }
    _goTo(_step - 1);
  }

  void _openTemplatePreview(BuildContext context, PedigreeReportTemplate template) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PedigreeTemplatePreviewPage(template: template),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        showCartAction: false,
        titleWidget: Text(
          localizedText(ar: 'إنشاء اشتراك جديد', en: 'Build your subscription'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        onBackPressed: () => _onBack(context),
      ),
      body: BlocBuilder<SubscriptionBuilderBloc, SubscriptionBuilderState>(
        builder: (context, state) {
          if (state.status == BuilderStatus.loading ||
              state.status == BuilderStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == BuilderStatus.error) {
            return _ErrorView(
              message: state.errorMessage ?? l.errorOccurred8,
              onRetry: () => context.read<SubscriptionBuilderBloc>().add(
                BuilderLoadRequested(),
              ),
            );
          }
          return Column(
            children: [
              _StepHeader(
                step: _step,
                stepCount: _stepCount,
                runningTotalAmounts: state.runningTotalAmounts,
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _durationStep(context, l, state),
                    _tierStep(context, l, state),
                    _templatesStep(context, l, state),
                    _addonsStep(context, l, state),
                  ],
                ),
              ),
              _BuilderFooter(
                step: _step,
                stepCount: _stepCount,
                canProceed: _canProceed(state),
                onBack: () => _onBack(context),
                onNext: () => _onNext(context, state),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _durationStep(
    BuildContext context,
    AppLocalizations l,
    SubscriptionBuilderState state,
  ) {
    if (state.durationPlans.isEmpty) {
      return _EmptyStepView(
        message: localizedText(
          ar: 'لا توجد خطط اشتراك متاحة حالياً',
          en: 'No subscription durations available right now',
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: [
        Text(
          localizedText(ar: 'اختر مدة الاشتراك', en: 'Choose the subscription duration'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...state.durationPlans.asMap().entries.map((entry) {
          final i = entry.key;
          final plan = entry.value;
          final s = _style(i);
          final selected = state.selectedDurationPlanId == plan.id;
          return Padding(
            padding: EdgeInsets.only(
              bottom: i < state.durationPlans.length - 1 ? 14 : 0,
            ),
            child: PlanCard(
              index: i,
              selectedIndex: selected ? i : -1,
              onTap: () => context.read<SubscriptionBuilderBloc>().add(
                BuilderDurationSelected(plan.id),
              ),
              name: plan.localizedName,
              priceEgp: plan.priceValue,
              currency: plan.currency,
              period: _periodStr(l, plan.durationDays),
              color: s.color,
              lightColor: s.light,
              icon: s.icon,
              badge: plan.isTrial
                  ? localizedText(ar: 'تجربة مجانية', en: 'Free trial')
                  : null,
              features: _durationFeatures(l, plan),
              showSubscribeButton: false,
            ),
          );
        }),
      ],
    );
  }

  Widget _tierStep(
    BuildContext context,
    AppLocalizations l,
    SubscriptionBuilderState state,
  ) {
    if (state.pedigreeTiers.isEmpty) {
      return _EmptyStepView(
        message: localizedText(
          ar: 'لا توجد باقات نسب متاحة حالياً',
          en: 'No pedigree tiers available right now',
        ),
      );
    }
    // The free trial only exists for the one-template tier.
    final isTrial = state.selectedDurationPlan?.isTrial ?? false;
    final tiers = isTrial
        ? state.pedigreeTiers
              .where((t) => t.code == kTrialPedigreeTierCode)
              .toList()
        : state.pedigreeTiers;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: [
        Text(
          localizedText(
            ar: 'اختر باقة عدد القوالب',
            en: 'Choose the template tier',
          ),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...tiers.asMap().entries.map((entry) {
          final i = entry.key;
          final tier = entry.value;
          final s = _style(i);
          final selected = state.selectedPedigreeTierId == tier.id;
          return Padding(
            padding: EdgeInsets.only(
              bottom: i < tiers.length - 1 ? 14 : 0,
            ),
            child: PlanCard(
              index: i,
              selectedIndex: selected ? i : -1,
              onTap: () => context.read<SubscriptionBuilderBloc>().add(
                BuilderTierSelected(tier.id),
              ),
              name: tier.localizedName,
              priceEgp: tier.priceValue,
              currency: tier.currency,
              period: _periodStr(l, state.selectedDurationPlan?.durationDays ?? 30),
              color: s.color,
              lightColor: s.light,
              icon: s.icon,
              badge: tier.isTemplateUnlimited && tier.isBirdUnlimited
                  ? localizedText(ar: 'غير محدود', en: 'Unlimited')
                  : null,
              features: _tierFeatures(tier),
              showSubscribeButton: false,
            ),
          );
        }),
      ],
    );
  }

  Widget _templatesStep(
    BuildContext context,
    AppLocalizations l,
    SubscriptionBuilderState state,
  ) {
    final noTemplateTier =
        !(state.selectedDurationPlan?.isTrial ?? false) &&
        !(state.selectedPedigreeTier?.isTemplateUnlimited ?? false) &&
        state.selectedPedigreeTier?.templateLimit == 0;
    if (state.templates.isEmpty && !noTemplateTier) {
      return _EmptyStepView(
        message: localizedText(
          ar: 'تعذر تحميل قائمة القوالب من مزود الخدمة حالياً.',
          en: 'Unable to load the template catalog from the provider right now.',
        ),
      );
    }
    final tier = state.selectedPedigreeTier;
    final isTrial = state.selectedDurationPlan?.isTrial ?? false;
    final unlimited = !isTrial && (tier?.isTemplateUnlimited ?? false);
    final limit = isTrial ? 1 : tier?.templateLimit;
    final noTemplates = !isTrial && !unlimited && limit == 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: [
        Text(
          localizedText(
            ar: 'اختر القوالب المتاحة لك',
            en: 'Choose your templates',
          ),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          noTemplates
              ? localizedText(
                  ar: 'هذه الباقة لا تتضمن قوالب — يمكنك المتابعة مباشرة.',
                  en: 'This tier has no template slots — you can just continue.',
                )
              : unlimited
              ? localizedText(
                  ar: 'باقتك تتيح جميع القوالب — يمكنك المتابعة مباشرة.',
                  en: 'Your tier unlocks every template — you can just continue.',
                )
              : localizedText(
                  ar: 'اخترت ${state.selectedTemplateIds.length} من $limit',
                  en:
                      '${state.selectedTemplateIds.length} of $limit selected',
                ),
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        if (!noTemplates)
        ...state.templates.map((template) {
          final selected =
              unlimited || state.selectedTemplateIds.contains(template.pdfId);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TemplateOptionTile(
              template: template,
              selected: selected,
              disabled: unlimited,
              onTap: unlimited
                  ? null
                  : () => context.read<SubscriptionBuilderBloc>().add(
                      BuilderTemplateToggled(template.pdfId),
                    ),
              onPreview: () => _openTemplatePreview(context, template),
            ),
          );
        }),
      ],
    );
  }

  Widget _addonsStep(
    BuildContext context,
    AppLocalizations l,
    SubscriptionBuilderState state,
  ) {
    if (state.addOns.isEmpty) {
      return _EmptyStepView(
        message: localizedText(
          ar: 'لا توجد إضافات متاحة حالياً',
          en: 'No add-ons available right now',
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: [
        Text(
          localizedText(ar: 'أضف إضافات اختيارية', en: 'Add optional add-ons'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          localizedText(
            ar: 'يمكنك تخطي هذه الخطوة والمتابعة بدون إضافات',
            en: 'You can skip this step and continue without any add-ons',
          ),
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        ...state.addOns.map((addon) {
          final selected = state.selectedAddonIds.contains(addon.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AddOnToggleTile(
              icon: _addonIcon(addon.code),
              name: addon.localizedName,
              description: addon.localizedDescription,
              price: addon.priceValue,
              currency: addon.currency,
              selected: selected,
              onChanged: (_) => context.read<SubscriptionBuilderBloc>().add(
                BuilderAddonToggled(addon.id),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _StepHeader extends StatelessWidget {
  final int step;
  final int stepCount;
  final List<CurrencyAmount> runningTotalAmounts;

  const _StepHeader({
    required this.step,
    required this.stepCount,
    required this.runningTotalAmounts,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          Row(
            children: List.generate(stepCount, (i) {
              final active = i <= step;
              return Expanded(
                child: Container(
                  margin: EdgeInsetsDirectional.only(
                    end: i < stepCount - 1 ? 6 : 0,
                  ),
                  height: 4,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localizedText(ar: 'الإجمالي', en: 'Total'),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              CurrencyGroupedTotal(
                runningTotalAmounts,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BuilderFooter extends StatelessWidget {
  final int step;
  final int stepCount;
  final bool canProceed;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const _BuilderFooter({
    required this.step,
    required this.stepCount,
    required this.canProceed,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isLastStep = step == stepCount - 1;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                localizedText(ar: 'رجوع', en: 'Back'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: canProceed ? onNext : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                isLastStep
                    ? localizedText(ar: 'مراجعة الفاتورة', en: 'Review invoice')
                    : localizedText(ar: 'التالي', en: 'Next'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStepView extends StatelessWidget {
  final String message;

  const _EmptyStepView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(AppLocalizations.of(context).retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One row = one declared state at a glance: checkbox (selected/unselected),
/// title, supported generations — plus an independent "Preview" action that
/// works regardless of selection.
class _TemplateOptionTile extends StatelessWidget {
  final PedigreeReportTemplate template;
  final bool selected;
  final bool disabled;
  final VoidCallback? onTap;
  final VoidCallback onPreview;

  const _TemplateOptionTile({
    required this.template,
    required this.selected,
    required this.disabled,
    required this.onTap,
    required this.onPreview,
  });

  String _generationsLabel() {
    if (template.generations.isEmpty) return '';
    final min = template.generations.reduce((a, b) => a < b ? a : b);
    final max = template.generations.reduce((a, b) => a > b ? a : b);
    return localizedText(
      ar: 'يدعم من $min إلى $max أجيال',
      en: 'Supports $min–$max generations',
    );
  }

  @override
  Widget build(BuildContext context) {
    // `displayTitle` (not the raw `title`/`reportName`) — the external
    // FastReport catalog returns some template titles only in Arabic even
    // under Accept-Language: en, and this getter already falls back to a
    // stable "Pedigree Template N" label for those on an English device.
    // Every sibling screen that lists these templates (picker, preview,
    // tree page) uses it; this tile had drifted to its own raw-title logic,
    // which is exactly why English users saw Arabic badge names here during
    // package activation.
    final title = template.displayTitle;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.primary : AppColors.textHint,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: disabled
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _generationsLabel(),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onPreview,
              icon: const Icon(Icons.visibility_outlined),
              color: AppColors.textSecondary,
              tooltip: localizedText(ar: 'معاينة', en: 'Preview'),
            ),
          ],
        ),
      ),
    );
  }
}
