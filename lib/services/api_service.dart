// lib/services/api_service.dart
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  static String get _baseUrl => dotenv.env['API_BASE_URL'] ?? 'https://fallback.com';

  static Uri get cropRanges => Uri.parse('$_baseUrl/soil');
  static Uri get soilLive => Uri.parse('$_baseUrl/soil_live');
  static Uri get weeklyAverage => Uri.parse('$_baseUrl/soil_average');
  static Uri get dailyHistory => Uri.parse('$_baseUrl/daily_av');

  static Future<http.Response> get(Uri uri) async {
    return http.get(uri);
  }
}