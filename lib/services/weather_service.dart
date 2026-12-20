import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../core/config/env_config.dart';

class WeatherData {
  final String locationName;
  final double temperatureC;
  final String condition;
  final int humidity;
  final double windSpeedKmh;
  final String rainInfo;
  final String advisory;

  WeatherData({
    required this.locationName,
    required this.temperatureC,
    required this.condition,
    required this.humidity,
    required this.windSpeedKmh,
    required this.rainInfo,
    required this.advisory,
  });
}

class WeatherService {
  static Future<WeatherData> fetchCurrentLocationWeather() async {
    final apiKey = EnvConfig.openWeatherApiKey;
    if (apiKey.isEmpty) {
      throw Exception('OpenWeather API key is not configured');
    }

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled. Please enable GPS.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied. Tap to grant permission.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permission permanently denied. Enable it in app settings.');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 12),
      ),
    );

    final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'lat': position.latitude.toString(),
      'lon': position.longitude.toString(),
      'appid': apiKey,
      'units': 'metric',
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      String reason = 'HTTP ${response.statusCode}';
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body['message'] != null) {
          reason = body['message'].toString();
        }
      } catch (_) {}
      throw Exception('Weather API error: $reason');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final main = (data['main'] as Map<String, dynamic>?) ?? {};
    final wind = (data['wind'] as Map<String, dynamic>?) ?? {};
    final clouds = (data['clouds'] as Map<String, dynamic>?) ?? {};
    final rain = data['rain'] as Map<String, dynamic>?;
    final weatherList = (data['weather'] as List?) ?? [];
    final weatherFirst = weatherList.isNotEmpty
        ? (weatherList.first as Map<String, dynamic>)
        : <String, dynamic>{};

    final temp = (main['temp'] as num?)?.toDouble() ?? 0.0;
    final humidity = (main['humidity'] as num?)?.toInt() ?? 0;
    // OpenWeather returns wind speed in m/s for metric; convert to km/h
    final windMs = (wind['speed'] as num?)?.toDouble() ?? 0.0;
    final windKmh = windMs * 3.6;

    final rawDesc = weatherFirst['description']?.toString() ?? 'Clear sky';
    final condition = rawDesc.isNotEmpty
        ? '${rawDesc[0].toUpperCase()}${rawDesc.substring(1)}'
        : 'Clear sky';

    String rainInfo;
    if (rain != null && rain['1h'] != null) {
      rainInfo = '${rain['1h']} mm';
    } else {
      final cloudPct = (clouds['all'] as num?)?.toInt() ?? 0;
      rainInfo = '$cloudPct% clouds';
    }

    final locationName = data['name']?.toString().trim().isNotEmpty == true
        ? data['name'].toString().trim()
        : 'Current Location';

    final advisory = _buildAdvisory(
      tempC: temp,
      humidity: humidity,
      condition: condition.toLowerCase(),
      hasRain: rain != null,
    );

    return WeatherData(
      locationName: locationName,
      temperatureC: temp,
      condition: condition,
      humidity: humidity,
      windSpeedKmh: windKmh,
      rainInfo: rainInfo,
      advisory: advisory,
    );
  }

  static String _buildAdvisory({
    required double tempC,
    required int humidity,
    required String condition,
    required bool hasRain,
  }) {
    if (hasRain || condition.contains('rain') || condition.contains('thunderstorm')) {
      return 'Rain expected. Avoid spraying pesticides and ensure proper field drainage.';
    }
    if (tempC >= 38) {
      return 'High heat today. Irrigate crops early morning or late evening.';
    }
    if (humidity >= 80) {
      return 'High humidity. Monitor crops for fungal or pest activity.';
    }
    return 'Good conditions for field work and crop management today.';
  }
}
