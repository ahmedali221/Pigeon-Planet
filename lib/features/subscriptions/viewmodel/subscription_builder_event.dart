import 'package:file_picker/file_picker.dart';

abstract class SubscriptionBuilderEvent {}

class BuilderLoadRequested extends SubscriptionBuilderEvent {}

class BuilderDurationSelected extends SubscriptionBuilderEvent {
  final int durationPlanId;
  BuilderDurationSelected(this.durationPlanId);
}

class BuilderTierSelected extends SubscriptionBuilderEvent {
  final int pedigreeTierId;
  BuilderTierSelected(this.pedigreeTierId);
}

/// Toggles one external FastReport `pdf_id` in/out of the selection the
/// customer is locking in for this subscription (`selected_template_ids`).
class BuilderTemplateToggled extends SubscriptionBuilderEvent {
  final int pdfId;
  BuilderTemplateToggled(this.pdfId);
}

class BuilderAddonToggled extends SubscriptionBuilderEvent {
  final int addonId;
  BuilderAddonToggled(this.addonId);
}

/// Calls the stateless authoritative `POST /quote/` right before the
/// invoice is shown.
class BuilderQuoteRequested extends SubscriptionBuilderEvent {}

/// Submits `POST /my-subscriptions/`. Omit [proofFile] for a trial duration
/// plan (activates instantly, no proof needed); otherwise it is required.
class BuilderSubmitRequested extends SubscriptionBuilderEvent {
  final PlatformFile? proofFile;
  final int? promotionGrantId;
  final String? paymentMethod;
  BuilderSubmitRequested({
    this.proofFile,
    this.promotionGrantId,
    this.paymentMethod,
  });
}

/// Clears a previous submit result/error so a page can be revisited cleanly.
class BuilderSubmitReset extends SubscriptionBuilderEvent {}
