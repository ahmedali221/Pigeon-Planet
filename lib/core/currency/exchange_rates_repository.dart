import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'currency_catalog.dart';
import 'exchange_rates_remote_datasource.dart';

/// Caches EGP-based exchange rates on disk so the app can format prices
/// instantly on launch (and offline) while a fresh fetch happens in the
/// background. Falls back to [CurrencyCatalog.fallbackRatesFromEgp] only
/// when neither a live fetch nor a disk cache is available.
abstract class ExchangeRatesRepository {
  Future<Map<String, double>> getRates();
}

class ExchangeRatesRepositoryImpl implements ExchangeRatesRepository {
  static const _ratesKey = 'exchange_rates_v1';
  static const _fetchedAtKey = 'exchange_rates_v1_fetched_at';
  static const _cacheTtl = Duration(hours: 12);

  final ExchangeRatesRemoteDataSource _remote;
  final FlutterSecureStorage _storage;

  Map<String, double>? _memoryRates;
  DateTime? _memoryFetchedAt;

  ExchangeRatesRepositoryImpl({
    required ExchangeRatesRemoteDataSource remote,
    FlutterSecureStorage? storage,
  }) : _remote = remote,
       _storage = storage ??
           const FlutterSecureStorage(
             aOptions: AndroidOptions(encryptedSharedPreferences: true),
           );

  @override
  Future<Map<String, double>> getRates() async {
    if (_memoryRates != null && !_isStale(_memoryFetchedAt)) {
      return _memoryRates!;
    }

    if (_memoryRates == null) {
      final disk = await _readDiskCache();
      if (disk != null) {
        _memoryRates = disk.rates;
        _memoryFetchedAt = disk.fetchedAt;
      }
    }

    try {
      final fresh = await _remote.fetchRates(
        baseCurrency: CurrencyCatalog.baseCurrency,
      );
      _memoryRates = fresh;
      _memoryFetchedAt = DateTime.now();
      unawaited(_writeDiskCache(fresh, _memoryFetchedAt!));
      return fresh;
    } catch (_) {
      return _memoryRates ?? CurrencyCatalog.fallbackRatesFromEgp;
    }
  }

  bool _isStale(DateTime? fetchedAt) {
    if (fetchedAt == null) return true;
    return DateTime.now().difference(fetchedAt) > _cacheTtl;
  }

  Future<({Map<String, double> rates, DateTime fetchedAt})?> _readDiskCache() async {
    try {
      final raw = await _storage.read(key: _ratesKey);
      final fetchedAtRaw = await _storage.read(key: _fetchedAtKey);
      if (raw == null || fetchedAtRaw == null) return null;
      final decoded = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final rates = decoded.map(
        (code, value) => MapEntry(code, (value as num).toDouble()),
      );
      return (rates: rates, fetchedAt: DateTime.parse(fetchedAtRaw));
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeDiskCache(
    Map<String, double> rates,
    DateTime fetchedAt,
  ) async {
    try {
      await Future.wait([
        _storage.write(key: _ratesKey, value: jsonEncode(rates)),
        _storage.write(
          key: _fetchedAtKey,
          value: fetchedAt.toIso8601String(),
        ),
      ]);
    } catch (_) {
      // Disk cache is best-effort; in-memory rates already hold for this session.
    }
  }
}
