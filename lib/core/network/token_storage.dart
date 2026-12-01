import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Minimal read/write/delete surface so [TokenStorage] can swap backends
/// without branching on `kIsWeb` at every call site.
abstract class _KeyValueStore {
  Future<void> write(String key, String value);
  Future<String?> read(String key);
  Future<void> delete(String key);
}

class _SecureStore implements _KeyValueStore {
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
  @override
  Future<String?> read(String key) => _storage.read(key: key);
  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// `flutter_secure_storage`'s web backend throws `OperationError` on
/// read/write in some browser contexts, hanging every authenticated request
/// forever with no surfaced error. Web is a dev/test target only (never
/// deployed), so plain SharedPreferences is an acceptable, unblocking swap.
class _WebStore implements _KeyValueStore {
  @override
  Future<void> write(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  @override
  Future<String?> read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  @override
  Future<void> delete(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}

class TokenStorage {
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _countryKey = 'customer_country';
  static const _currencyKey = 'customer_currency';
  static const _guestDeviceKey = 'guest_device_id';

  final _KeyValueStore _storage;

  TokenStorage() : _storage = kIsWeb ? _WebStore() : _SecureStore();

  Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    await Future.wait([
      _storage.write(_accessKey, access),
      _storage.write(_refreshKey, refresh),
    ]);
  }

  Future<String?> getAccessToken() => _storage.read(_accessKey);

  Future<String?> getRefreshToken() => _storage.read(_refreshKey);

  Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(_accessKey),
      _storage.delete(_refreshKey),
    ]);
  }

  Future<bool> hasTokens() async {
    final token = await _storage.read(_accessKey);
    return token != null && token.isNotEmpty;
  }

  Future<void> saveCustomerMeta({
    required String country,
    required String currency,
  }) async {
    await Future.wait([
      _storage.write(_countryKey, country),
      _storage.write(_currencyKey, currency),
    ]);
  }

  Future<({String country, String currency})?> getCustomerMeta() async {
    final country = await _storage.read(_countryKey);
    final currency = await _storage.read(_currencyKey);
    if (country == null || currency == null) return null;
    return (country: country, currency: currency);
  }

  Future<void> clearCustomerMeta() async {
    await Future.wait([
      _storage.delete(_countryKey),
      _storage.delete(_currencyKey),
    ]);
  }

  /// Stable per-install id so the backend reuses the same guest account
  /// instead of creating a new one on every "browse as guest" tap.
  Future<String> getOrCreateGuestDeviceId() async {
    final existing = await _storage.read(_guestDeviceKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final id = List.generate(
      32,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
    await _storage.write(_guestDeviceKey, id);
    return id;
  }
}
