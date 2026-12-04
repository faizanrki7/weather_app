import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static Future<Map<String, dynamic>> fetchWeather(String city) async {
    final searchUrl = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': city, 'count': '1', 'language': 'en', 'format': 'json'
    });
    final search = await http.get(searchUrl).timeout(const Duration(seconds: 15));
    if (search.statusCode != 200) throw Exception('City search failed.');
    final results = jsonDecode(search.body)['results'] as List?;
    if (results == null || results.isEmpty) throw Exception('City not found.');
    final place = results.first;
    final weatherUrl = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': place['latitude'].toString(),
      'longitude': place['longitude'].toString(),
      'current': 'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
      'temperature_unit': 'celsius', 'wind_speed_unit': 'kmh',
      'timezone': 'auto'
    });
    final response = await http.get(weatherUrl).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw Exception('Weather request failed.');
    final current = jsonDecode(response.body)['current'];
    return {
      'city': '${place['name']}, ${place['country'] ?? ''}',
      'temperature': (current['temperature_2m'] as num).toDouble(),
      'condition': conditionName((current['weather_code'] as num).toInt()),
      'humidity': (current['relative_humidity_2m'] as num).toInt(),
      'wind': (current['wind_speed_10m'] as num).toDouble(),
      'date': current['time'].toString(),
    };
  }

  static String conditionName(int code) {
    if (code == 0) return 'Clear sky';
    if (code == 1 || code == 2) return 'Partly cloudy';
    if (code == 3) return 'Cloudy';
    if (code == 45 || code == 48) return 'Fog';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain showers';
    if (code == 85 || code == 86) return 'Snow showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Unknown';
  }
}
