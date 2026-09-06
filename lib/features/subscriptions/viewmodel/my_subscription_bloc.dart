import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../model/datasources/subscriptions_remote_datasource.dart';
import '../model/subscription_model.dart';
import 'my_subscription_event.dart';
import 'my_subscription_state.dart';

class MySubscriptionBloc
    extends Bloc<MySubscriptionEvent, MySubscriptionState> {
  final SubscriptionsRemoteDataSource _datasource;

  MySubscriptionBloc({required SubscriptionsRemoteDataSource datasource})
    : _datasource = datasource,
      super(const MySubscriptionState()) {
    on<MySubscriptionLoadRequested>(_onLoad);
    on<MySubscriptionCancelRequested>(_onCancel);
    on<MySubscriptionExportRequested>(_onExport);
    on<MySubscriptionExportHandled>(_onExportHandled);
  }

  Future<({SubscriptionModel? active, SubscriptionModel? pending})>
  _fetchActiveAndPending() async {
    SubscriptionModel? active;
    List<SubscriptionModel>? all;
    await Future.wait([
      _datasource.fetchActiveSubscription().then((v) => active = v),
      _datasource.fetchMySubscriptions().then((v) => all = v),
    ]);
    SubscriptionModel? pending;
    for (final sub in all ?? const <SubscriptionModel>[]) {
      if (sub.isPending) {
        pending = sub;
        break;
      }
    }
    return (active: active, pending: pending);
  }

  Future<void> _onLoad(
    MySubscriptionLoadRequested event,
    Emitter<MySubscriptionState> emit,
  ) async {
    emit(state.copyWith(status: MySubscriptionStatus.loading));
    try {
      final result = await _fetchActiveAndPending();
      // Only worth checking the other profile type when this one has no
      // active package of its own — it's purely informational context for
      // the empty-state banner, not needed once a real package is shown.
      final otherProfileStatus = result.active == null
          ? await _datasource.fetchOtherProfileStatus()
          : null;
      emit(
        state.copyWith(
          status: MySubscriptionStatus.loaded,
          active: result.active,
          clearActive: result.active == null,
          pending: result.pending,
          clearPending: result.pending == null,
          otherProfileStatus: otherProfileStatus,
          clearOtherProfileStatus: otherProfileStatus == null,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: MySubscriptionStatus.error,
          errorMessage: localizedText(
            ar:
                'تعذر تحميل بيانات الاشتراك. تحقق من اتصالك وحاول مجدداً.',
            en:
                'Unable to load your subscription. Check your connection and try again.',
          ),
        ),
      );
    }
  }

  Future<void> _onCancel(
    MySubscriptionCancelRequested event,
    Emitter<MySubscriptionState> emit,
  ) async {
    emit(state.copyWith(cancelling: true, clearCancelError: true));
    try {
      await _datasource.cancelSubscription(
        event.subscriptionId,
        reason: event.reason,
      );
      final result = await _fetchActiveAndPending();
      emit(
        state.copyWith(
          cancelling: false,
          active: result.active,
          clearActive: result.active == null,
          pending: result.pending,
          clearPending: result.pending == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          cancelling: false,
          cancelError: e.toString().isNotEmpty
              ? e.toString()
              : localizedText(
                  ar: 'فشل إلغاء الطلب. حاول مرة أخرى.',
                  en: 'Failed to cancel the request. Try again.',
                ),
        ),
      );
    }
  }

  Future<void> _onExport(
    MySubscriptionExportRequested event,
    Emitter<MySubscriptionState> emit,
  ) async {
    emit(
      state.copyWith(
        exporting: true,
        clearExportError: true,
        clearExportBytes: true,
      ),
    );
    try {
      final bytes = await _datasource.exportExcel();
      emit(state.copyWith(exporting: false, exportBytes: bytes));
    } catch (e) {
      emit(
        state.copyWith(
          exporting: false,
          exportError: e.toString().isNotEmpty
              ? e.toString()
              : localizedText(
                  ar: 'تعذر تصدير البيانات. حاول مرة أخرى.',
                  en: 'Unable to export the data. Try again.',
                ),
        ),
      );
    }
  }

  void _onExportHandled(
    MySubscriptionExportHandled event,
    Emitter<MySubscriptionState> emit,
  ) {
    emit(state.copyWith(clearExportBytes: true));
  }
}
