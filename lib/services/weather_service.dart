import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String _apiKey = "91932c4ae6d1aef73d1e6598cdd4f64e";
  static const String _baseUrl = "https://api.openweathermap.org/data/2.5";

  /// Get current weather by city name
  Future<Weather?> getWeatherByCity(String city) async {
    try {
      final response = await http.get(
        Uri.parse("$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Weather.fromJson(data);
      } else {
        print("Error: ${response.body}");
        return null;
      }
    } catch (e) {
      print("Exception: $e");
      return null;
    }
  }

  /// Get current weather by coordinates (lat, lon)
  Future<Weather?> getWeatherByLocation(double lat, double lon) async {
    try {
      final response = await http.get(
        Uri.parse("$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Weather.fromJson(data);
      } else {
        print("Error: ${response.body}");
        return null;
      }
    } catch (e) {
      print("Exception: $e");
      return null;
    }
  }

  /// Get 5-day forecast by city name
  Future<List<Weather>> getForecastByCity(String city) async {
    try {
      final response = await http.get(
        Uri.parse("$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List forecasts = data["list"];

        return forecasts.map((item) {
          return Weather(
            cityName: data["city"]["name"],
            temperature: (item["main"]["temp"] as num).toDouble(),
            description: item["weather"][0]["description"],
            icon: item["weather"][0]["icon"],
            feelsLike: (item["main"]["feels_like"] as num).toDouble(),
            humidity: item["main"]["humidity"],
          );
        }).toList();
      } else {
        print("Error: ${response.body}");
        return [];
      }
    } catch (e) {
      print("Exception: $e");
      return [];
    }
  }
}
