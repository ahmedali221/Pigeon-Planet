import 'package:equatable/equatable.dart';

import '../../../core/currency/currency_amount.dart';
import '../../pedigrees/model/pedigree_report_template.dart';
import '../model/add_on_model.dart';
import '../model/duration_plan_model.dart';
import '../model/pedigree_tier_model.dart';
import '../model/quote_model.dart';
import '../model/subscription_model.dart';

enum BuilderStatus { initial, loading, loaded, error }

class SubscriptionBuilderState extends Equatable {
  final BuilderStatus status;
  final List<DurationPlanModel> durationPlans;
  final List<PedigreeTierModel> pedigreeTiers;
  final List<AddOnModel> addOns;
  final int? selectedDurationPlanId;
  final int? selectedPedigreeTierId;
  final Set<int> selectedAddonIds;
  final List<PedigreeReportTemplate> templates;
  final Set<int> selectedTemplateIds;
  final String? errorMessage;

  final bool quoteLoading;
  final QuoteModel? quote;
  final String? quoteError;

  final bool submitting;
  final SubscriptionModel? createdSubscription;
  final String? submitError;

  const SubscriptionBuilderState({
    this.status = BuilderStatus.initial,
    this.durationPlans = const [],
    this.pedigreeTiers = const [],
    this.addOns = const [],
    this.selectedDurationPlanId,
    this.selectedPedigreeTierId,
    this.selectedAddonIds = const {},
    this.templates = const [],
    this.selectedTemplateIds = const {},
    this.errorMessage,
    this.quoteLoading = false,
    this.quote,
    this.quoteError,
    this.submitting = false,
    this.createdSubscription,
    this.submitError,
  });

  DurationPlanModel? get selectedDurationPlan {
    final id = selectedDurationPlanId;
    if (id == null) return null;
    for (final plan in durationPlans) {
      if (plan.id == id) return plan;
    }
    return null;
  }

  PedigreeTierModel? get selectedPedigreeTier {
    final id = selectedPedigreeTierId;
    if (id == null) return null;
    for (final tier in pedigreeTiers) {
      if (tier.id == id) return tier;
    }
    return null;
  }

  List<AddOnModel> get selectedAddons =>
      addOns.where((a) => selectedAddonIds.contains(a.id)).toList();

  /// Client-side running total from the already-fetched catalog prices, for
  /// instant per-tap feedback — the authoritative total is [quote].
  double get runningTotal {
    double total = 0;
    final duration = selectedDurationPlan;
    if (duration != null) total += duration.priceValue;
    final tier = selectedPedigreeTier;
    if (tier != null) total += tier.priceValue;
    for (final addon in selectedAddons) {
      total += addon.priceValue;
    }
    return total;
  }

  /// Same running total as [runningTotal], but each component keeps its own
  /// admin-set currency (duration/tier/add-ons may not all share one) — for
  /// [CurrencyGroupedTotal], which converts+sums into the viewer's own
  /// currency instead of naively summing raw numbers across currencies.
  List<CurrencyAmount> get runningTotalAmounts {
    final amounts = <CurrencyAmount>[];
    final duration = selectedDurationPlan;
    if (duration != null) {
      amounts.add(
        CurrencyAmount(currency: duration.currency, amount: duration.priceValue),
      );
    }
    final tier = selectedPedigreeTier;
    if (tier != null) {
      amounts.add(
        CurrencyAmount(currency: tier.currency, amount: tier.priceValue),
      );
    }
    for (final addon in selectedAddons) {
      amounts.add(
        CurrencyAmount(currency: addon.currency, amount: addon.priceValue),
      );
    }
    return amounts;
  }

  bool get canProceedFromDuration => selectedDurationPlanId != null;
  bool get canProceedFromTier => selectedPedigreeTierId != null;

  /// Mirrors the backend's `_validate_template_selection`: a trial always
  /// needs exactly one template; an unlimited tier needs none; a capped tier
  /// needs 1..limit inclusive (a tier with 0 slots needs none).
  bool get canProceedFromTemplates {
    final duration = selectedDurationPlan;
    final tier = selectedPedigreeTier;
    if (duration == null || tier == null) return false;
    if (duration.isTrial) return selectedTemplateIds.length == 1;
    if (tier.isTemplateUnlimited) return true;
    final limit = tier.templateLimit ?? 0;
    // A tier with no template slots needs no selection at all.
    if (limit == 0) return true;
    return selectedTemplateIds.isNotEmpty &&
        selectedTemplateIds.length <= limit;
  }

  SubscriptionBuilderState copyWith({
    BuilderStatus? status,
    List<DurationPlanModel>? durationPlans,
    List<PedigreeTierModel>? pedigreeTiers,
    List<AddOnModel>? addOns,
    int? selectedDurationPlanId,
    int? selectedPedigreeTierId,
    Set<int>? selectedAddonIds,
    List<PedigreeReportTemplate>? templates,
    Set<int>? selectedTemplateIds,
    String? errorMessage,
    bool? quoteLoading,
    QuoteModel? quote,
    bool clearQuote = false,
    String? quoteError,
    bool clearQuoteError = false,
    bool? submitting,
    SubscriptionModel? createdSubscription,
    bool clearCreatedSubscription = false,
    String? submitError,
    bool clearSubmitError = false,
  }) {
    return SubscriptionBuilderState(
      status: status ?? this.status,
      durationPlans: durationPlans ?? this.durationPlans,
      pedigreeTiers: pedigreeTiers ?? this.pedigreeTiers,
      addOns: addOns ?? this.addOns,
      selectedDurationPlanId:
          selectedDurationPlanId ?? this.selectedDurationPlanId,
      selectedPedigreeTierId:
          selectedPedigreeTierId ?? this.selectedPedigreeTierId,
      selectedAddonIds: selectedAddonIds ?? this.selectedAddonIds,
      templates: templates ?? this.templates,
      selectedTemplateIds: selectedTemplateIds ?? this.selectedTemplateIds,
      errorMessage: errorMessage ?? this.errorMessage,
      quoteLoading: quoteLoading ?? this.quoteLoading,
      quote: clearQuote ? null : (quote ?? this.quote),
      quoteError: clearQuoteError ? null : (quoteError ?? this.quoteError),
      submitting: submitting ?? this.submitting,
      createdSubscription: clearCreatedSubscription
          ? null
          : (createdSubscription ?? this.createdSubscription),
      submitError: clearSubmitError ? null : (submitError ?? this.submitError),
    );
  }

  @override
  List<Object?> get props => [
    status,
    durationPlans,
    pedigreeTiers,
    addOns,
    selectedDurationPlanId,
    selectedPedigreeTierId,
    selectedAddonIds,
    templates,
    selectedTemplateIds,
    errorMessage,
    quoteLoading,
    quote,
    quoteError,
    submitting,
    createdSubscription,
    submitError,
  ];
}
