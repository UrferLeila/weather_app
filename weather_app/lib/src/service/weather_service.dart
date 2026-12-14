import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:weather_app/src/features/domain/weather_record.dart';

class WeatherService {
  static const String baseUrl = "https://localhost:7027";

  Future<List<WeatherRecord>> fetchWeatherData(String sensorName) async {
    final uri = Uri.parse("$baseUrl/api/meteo/$sensorName");
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body) as List<dynamic>;
      return body
          .map(
            (dynamic item) =>
                WeatherRecord.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } else {
      throw Exception(
        "Erreur lors du chargement de '$sensorName' (${response.statusCode})",
      );
    }
  }
}
