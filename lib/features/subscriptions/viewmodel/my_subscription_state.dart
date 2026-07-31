import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../model/subscription_model.dart';

enum MySubscriptionStatus { initial, loading, loaded, error }

class MySubscriptionState extends Equatable {
  final MySubscriptionStatus status;
  final SubscriptionModel? active;
  final SubscriptionModel? pending;
  final String? errorMessage;

  final bool cancelling;
  final String? cancelError;

  final bool exporting;
  final Uint8List? exportBytes;
  final String? exportError;

  const MySubscriptionState({
    this.status = MySubscriptionStatus.initial,
    this.active,
    this.pending,
    this.errorMessage,
    this.cancelling = false,
    this.cancelError,
    this.exporting = false,
    this.exportBytes,
    this.exportError,
  });

  MySubscriptionState copyWith({
    MySubscriptionStatus? status,
    SubscriptionModel? active,
    bool clearActive = false,
    SubscriptionModel? pending,
    bool clearPending = false,
    String? errorMessage,
    bool? cancelling,
    String? cancelError,
    bool clearCancelError = false,
    bool? exporting,
    Uint8List? exportBytes,
    bool clearExportBytes = false,
    String? exportError,
    bool clearExportError = false,
  }) {
    return MySubscriptionState(
      status: status ?? this.status,
      active: clearActive ? null : (active ?? this.active),
      pending: clearPending ? null : (pending ?? this.pending),
      errorMessage: errorMessage ?? this.errorMessage,
      cancelling: cancelling ?? this.cancelling,
      cancelError: clearCancelError ? null : (cancelError ?? this.cancelError),
      exporting: exporting ?? this.exporting,
      exportBytes: clearExportBytes ? null : (exportBytes ?? this.exportBytes),
      exportError: clearExportError ? null : (exportError ?? this.exportError),
    );
  }

  @override
  List<Object?> get props => [
    status,
    active,
    pending,
    errorMessage,
    cancelling,
    cancelError,
    exporting,
    exportBytes,
    exportError,
  ];
}
