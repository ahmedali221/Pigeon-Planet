import 'package:dio/dio.dart';
import '../locale/localized_text.dart';

/// Fetches live EGP-based exchange rates from a free, key-less public API.
/// This is intentionally a plain [Dio] instance (not [DioClient]) — the
/// target host is a third-party FX service, not the PPW backend, and the
/// call needs neither auth headers nor the backend's error mapping.
abstract class ExchangeRatesRemoteDataSource {
  /// Returns a map of currency code -> units of that currency per 1 unit of
  /// [baseCurrency] (e.g. `{'USD': 0.021, 'SAR': 0.078, ...}`).
  Future<Map<String, double>> fetchRates({required String baseCurrency});
}

class RealExchangeRatesRemoteDataSource
    implements ExchangeRatesRemoteDataSource {
  final Dio _dio;

  RealExchangeRatesRemoteDataSource({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
            ),
          );

  @override
  Future<Map<String, double>> fetchRates({required String baseCurrency}) async {
    final response = await _dio.get(
      'https://open.er-api.com/v6/latest/$baseCurrency',
    );
    final data = response.data;
    if (data is! Map || data['result'] != 'success' || data['rates'] is! Map) {
      throw FormatException(
        localizedText(
          ar: 'شكل استجابة أسعار الصرف غير متوقع',
          en: 'Unexpected exchange rate response shape',
        ),
      );
    }
    final rates = Map<String, dynamic>.from(data['rates'] as Map);
    return rates.map(
      (code, value) => MapEntry(code, (value as num).toDouble()),
    );
  }
}
