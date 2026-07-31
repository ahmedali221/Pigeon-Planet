import 'package:equatable/equatable.dart';

import '../model/backup_snapshot_model.dart';

enum BackupsStatus { initial, loading, loaded, error }

class BackupsState extends Equatable {
  final BackupsStatus status;
  final List<BackupSnapshotModel> backups;
  final String? errorMessage;
  final bool creating;
  final String? createError;

  const BackupsState({
    this.status = BackupsStatus.initial,
    this.backups = const [],
    this.errorMessage,
    this.creating = false,
    this.createError,
  });

  BackupsState copyWith({
    BackupsStatus? status,
    List<BackupSnapshotModel>? backups,
    String? errorMessage,
    bool? creating,
    String? createError,
    bool clearCreateError = false,
  }) {
    return BackupsState(
      status: status ?? this.status,
      backups: backups ?? this.backups,
      errorMessage: errorMessage ?? this.errorMessage,
      creating: creating ?? this.creating,
      createError: clearCreateError ? null : (createError ?? this.createError),
    );
  }

  @override
  List<Object?> get props => [
    status,
    backups,
    errorMessage,
    creating,
    createError,
  ];
}
