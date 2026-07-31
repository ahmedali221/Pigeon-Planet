abstract class MySubscriptionEvent {}

class MySubscriptionLoadRequested extends MySubscriptionEvent {}

class MySubscriptionCancelRequested extends MySubscriptionEvent {
  final int subscriptionId;
  final String? reason;
  MySubscriptionCancelRequested(this.subscriptionId, {this.reason});
}

/// Requires the `export` add-on active on the current subscription — the
/// resulting bytes are surfaced via [MySubscriptionState.exportBytes] for
/// the view to save/share, then cleared with [MySubscriptionExportHandled].
class MySubscriptionExportRequested extends MySubscriptionEvent {}

class MySubscriptionExportHandled extends MySubscriptionEvent {}
