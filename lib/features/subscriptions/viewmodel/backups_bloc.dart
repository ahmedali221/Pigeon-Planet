import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../model/datasources/subscriptions_remote_datasource.dart';
import 'backups_event.dart';
import 'backups_state.dart';

class BackupsBloc extends Bloc<BackupsEvent, BackupsState> {
  final SubscriptionsRemoteDataSource _datasource;

  BackupsBloc({required SubscriptionsRemoteDataSource datasource})
    : _datasource = datasource,
      super(const BackupsState()) {
    on<BackupsLoadRequested>(_onLoad);
    on<BackupCreateRequested>(_onCreate);
  }

  Future<void> _onLoad(
    BackupsLoadRequested event,
    Emitter<BackupsState> emit,
  ) async {
    emit(state.copyWith(status: BackupsStatus.loading));
    try {
      final backups = await _datasource.fetchBackups();
      emit(state.copyWith(status: BackupsStatus.loaded, backups: backups));
    } catch (_) {
      emit(
        state.copyWith(
          status: BackupsStatus.error,
          errorMessage: localizedText(
            ar: 'تعذر تحميل النسخ الاحتياطية. تحقق من اتصالك وحاول مجدداً.',
            en: 'Unable to load backups. Check your connection and try again.',
          ),
        ),
      );
    }
  }

  Future<void> _onCreate(
    BackupCreateRequested event,
    Emitter<BackupsState> emit,
  ) async {
    emit(state.copyWith(creating: true, clearCreateError: true));
    try {
      await _datasource.createBackup();
      final backups = await _datasource.fetchBackups();
      emit(
        state.copyWith(
          creating: false,
          status: BackupsStatus.loaded,
          backups: backups,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          creating: false,
          createError: e.toString().isNotEmpty
              ? e.toString()
              : localizedText(
                  ar: 'فشل إنشاء النسخة الاحتياطية. حاول مرة أخرى.',
                  en: 'Failed to create a backup. Try again.',
                ),
        ),
      );
    }
  }
}
