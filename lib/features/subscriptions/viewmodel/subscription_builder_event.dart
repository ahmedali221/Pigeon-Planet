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
  BuilderSubmitRequested({this.proofFile});
}

/// Clears a previous submit result/error so a page can be revisited cleanly.
class BuilderSubmitReset extends SubscriptionBuilderEvent {}
