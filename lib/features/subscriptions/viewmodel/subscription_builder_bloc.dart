import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../../pedigrees/model/pedigree_report_template.dart';
import '../../pedigrees/model/pedigrees_repository.dart';
import '../model/add_on_model.dart';
import '../model/datasources/subscriptions_remote_datasource.dart';
import '../model/duration_plan_model.dart';
import '../model/pedigree_tier_model.dart';
import 'subscription_builder_event.dart';
import 'subscription_builder_state.dart';

class SubscriptionBuilderBloc
    extends Bloc<SubscriptionBuilderEvent, SubscriptionBuilderState> {
  final SubscriptionsRemoteDataSource _datasource;
  final PedigreesRepository _pedigreesRepository;

  SubscriptionBuilderBloc({
    required SubscriptionsRemoteDataSource datasource,
    required PedigreesRepository pedigreesRepository,
  }) : _datasource = datasource,
       _pedigreesRepository = pedigreesRepository,
       super(const SubscriptionBuilderState()) {
    on<BuilderLoadRequested>(_onLoad);
    on<BuilderDurationSelected>(_onDurationSelected);
    on<BuilderTierSelected>(_onTierSelected);
    on<BuilderTemplateToggled>(_onTemplateToggled);
    on<BuilderAddonToggled>(_onAddonToggled);
    on<BuilderQuoteRequested>(_onQuoteRequested);
    on<BuilderSubmitRequested>(_onSubmitRequested);
    on<BuilderSubmitReset>(_onSubmitReset);
  }

  Future<void> _onLoad(
    BuilderLoadRequested event,
    Emitter<SubscriptionBuilderState> emit,
  ) async {
    emit(state.copyWith(status: BuilderStatus.loading));
    try {
      List<DurationPlanModel>? durationPlans;
      List<PedigreeTierModel>? pedigreeTiers;
      List<AddOnModel>? addOns;
      List<PedigreeReportTemplate> templates = const [];

      await Future.wait([
        _datasource.fetchDurationPlans().then((v) => durationPlans = v),
        _datasource.fetchPedigreeTiers().then((v) => pedigreeTiers = v),
        _datasource.fetchAddOns().then((v) => addOns = v),
        // Best-effort: the external template provider being unreachable
        // shouldn't block the whole builder — templates just show empty and
        // the step surfaces its own retry affordance.
        _pedigreesRepository
            .fetchReportTemplates(forSubscription: true)
            .then(
              (either) => templates = either.fold((_) => const [], (v) => v),
            ),
      ]);

      final sortedDurations = [...?durationPlans]
        ..sort((a, b) => a.order.compareTo(b.order));
      final sortedTiers = [...?pedigreeTiers]
        ..sort((a, b) => a.order.compareTo(b.order));
      final sortedAddons = [...?addOns]
        ..sort((a, b) => a.order.compareTo(b.order));

      emit(
        state.copyWith(
          status: BuilderStatus.loaded,
          durationPlans: sortedDurations,
          pedigreeTiers: sortedTiers,
          addOns: sortedAddons,
          templates: templates,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: BuilderStatus.error,
          errorMessage: localizedText(
            ar: 'تعذر تحميل خطط الاشتراك. تحقق من اتصالك وحاول مجدداً.',
            en: 'Unable to load subscription plans. Check your connection and try again.',
          ),
        ),
      );
    }
  }

  void _onDurationSelected(
    BuilderDurationSelected event,
    Emitter<SubscriptionBuilderState> emit,
  ) {
    final plan = state.durationPlans.where((p) => p.id == event.durationPlanId);
    if (plan.isNotEmpty && plan.first.isTrial) {
      // The free trial is locked to the one-template tier (same rule the
      // server enforces): pick it for the user and keep at most one template.
      final trialTier = state.pedigreeTiers.where(
        (t) => t.code == kTrialPedigreeTierCode,
      );
      emit(
        state.copyWith(
          selectedDurationPlanId: event.durationPlanId,
          selectedPedigreeTierId: trialTier.isNotEmpty
              ? trialTier.first.id
              : state.selectedPedigreeTierId,
          selectedTemplateIds: state.selectedTemplateIds.take(1).toSet(),
        ),
      );
      return;
    }
    emit(state.copyWith(selectedDurationPlanId: event.durationPlanId));
  }

  void _onTierSelected(
    BuilderTierSelected event,
    Emitter<SubscriptionBuilderState> emit,
  ) {
    var selectedTemplateIds = state.selectedTemplateIds;
    final tier = state.pedigreeTiers.where((t) => t.id == event.pedigreeTierId);
    // A free trial only works with the trial tier — ignore any other pick.
    if ((state.selectedDurationPlan?.isTrial ?? false) &&
        tier.isNotEmpty &&
        tier.first.code != kTrialPedigreeTierCode) {
      return;
    }
    if (tier.isNotEmpty && !tier.first.isTemplateUnlimited) {
      final limit = tier.first.templateLimit ?? 0;
      if (selectedTemplateIds.length > limit) {
        selectedTemplateIds = selectedTemplateIds.take(limit).toSet();
      }
    }
    emit(
      state.copyWith(
        selectedPedigreeTierId: event.pedigreeTierId,
        selectedTemplateIds: selectedTemplateIds,
      ),
    );
  }

  void _onTemplateToggled(
    BuilderTemplateToggled event,
    Emitter<SubscriptionBuilderState> emit,
  ) {
    final updated = Set<int>.from(state.selectedTemplateIds);
    if (!updated.remove(event.pdfId)) {
      final tier = state.selectedPedigreeTier;
      final isTrial = state.selectedDurationPlan?.isTrial ?? false;
      // Clear the trial's previous single pick *before* checking capacity —
      // otherwise the stale pre-clear length makes a trial swap (replacing
      // template A with template B) look like it's already at the 1-item
      // cap, and the toggle is silently dropped instead of swapping.
      if (isTrial) updated.clear();
      final limit = isTrial ? 1 : tier?.templateLimit;
      final unlimited = !isTrial && (tier?.isTemplateUnlimited ?? false);
      if (unlimited || limit == null || updated.length < limit) {
        updated.add(event.pdfId);
      } else {
        return;
      }
    }
    emit(state.copyWith(selectedTemplateIds: updated));
  }

  void _onAddonToggled(
    BuilderAddonToggled event,
    Emitter<SubscriptionBuilderState> emit,
  ) {
    final updated = Set<int>.from(state.selectedAddonIds);
    if (!updated.remove(event.addonId)) updated.add(event.addonId);
    emit(state.copyWith(selectedAddonIds: updated));
  }

  Future<void> _onQuoteRequested(
    BuilderQuoteRequested event,
    Emitter<SubscriptionBuilderState> emit,
  ) async {
    final durationId = state.selectedDurationPlanId;
    final tierId = state.selectedPedigreeTierId;
    if (durationId == null || tierId == null) return;
    emit(state.copyWith(quoteLoading: true, clearQuoteError: true));
    try {
      final quote = await _datasource.quote(
        durationPlanId: durationId,
        pedigreeTierId: tierId,
        addonIds: state.selectedAddonIds.toList(),
        templateIds: state.selectedTemplateIds.toList(),
      );
      emit(
        state.copyWith(
          quoteLoading: false,
          quote: quote,
          clearQuoteError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          quoteLoading: false,
          quoteError: e.toString().isNotEmpty
              ? e.toString()
              : localizedText(
                  ar: 'تعذر حساب السعر. حاول مرة أخرى.',
                  en: 'Unable to calculate the price. Try again.',
                ),
        ),
      );
    }
  }

  Future<void> _onSubmitRequested(
    BuilderSubmitRequested event,
    Emitter<SubscriptionBuilderState> emit,
  ) async {
    final durationId = state.selectedDurationPlanId;
    final tierId = state.selectedPedigreeTierId;
    if (durationId == null || tierId == null) return;
    emit(
      state.copyWith(
        submitting: true,
        clearSubmitError: true,
        clearCreatedSubscription: true,
      ),
    );
    try {
      final created = await _datasource.createSubscription(
        durationPlanId: durationId,
        pedigreeTierId: tierId,
        addonIds: state.selectedAddonIds.toList(),
        templateIds: state.selectedTemplateIds.toList(),
        proofFile: event.proofFile,
        promotionGrantId: event.promotionGrantId,
        paymentMethod: event.paymentMethod,
      );
      emit(state.copyWith(submitting: false, createdSubscription: created));
    } catch (e) {
      emit(
        state.copyWith(
          submitting: false,
          submitError: e.toString().isNotEmpty
              ? e.toString()
              : localizedText(
                  ar: 'فشل تقديم طلب الاشتراك. حاول مرة أخرى.',
                  en: 'Failed to submit the subscription request. Try again.',
                ),
        ),
      );
    }
  }

  void _onSubmitReset(
    BuilderSubmitReset event,
    Emitter<SubscriptionBuilderState> emit,
  ) {
    emit(
      state.copyWith(clearSubmitError: true, clearCreatedSubscription: true),
    );
  }
}
