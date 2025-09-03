import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';
import 'forecast_screen.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _cityController = TextEditingController();

  Weather? _currentWeather;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchWeatherByLocation();
  }

  /// ✅ Fetch weather by current location with runtime permission handling
  Future<void> _fetchWeatherByLocation() async {
    setState(() => _isLoading = true);

    try {
      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        setState(() {
          _isLoading = false;
          _currentWeather = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location permission denied")),
        );
        return;
      }

      // Get current location
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Fetch weather using coordinates
      final weather = await _weatherService.getWeatherByLocation(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _currentWeather = weather;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print("Error fetching location weather: $e");
    }
  }

  /// ✅ Fetch weather by city name
  Future<void> _fetchWeatherByCity(String city) async {
    setState(() => _isLoading = true);

    final weather = await _weatherService.getWeatherByCity(city);

    setState(() {
      _currentWeather = weather;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Weather App"),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search Bar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    decoration: InputDecoration(
                      hintText: "Enter city name",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                  onPressed: () {
                    if (_cityController.text.isNotEmpty) {
                      _fetchWeatherByCity(_cityController.text);
                    }
                  },
                  child: const Icon(Icons.search, color: Colors.white),
                )
              ],
            ),
            const SizedBox(height: 20),

            // Loader or Weather Card
            _isLoading
                ? const CircularProgressIndicator(color: AppColors.primary)
                : _currentWeather == null
                ? const Text("No weather data", style: AppStyles.subHeading)
                : Card(
              color: AppColors.cardBackground,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(_currentWeather!.cityName,
                        style: AppStyles.heading),
                    const SizedBox(height: 10),
                    Image.network(
                      "https://openweathermap.org/img/wn/${_currentWeather!.icon}@2x.png",
                      height: 80,
                    ),
                    Text(
                      "${_currentWeather!.temperature.toStringAsFixed(1)} °C",
                      style: AppStyles.temperature,
                    ),
                    Text(_currentWeather!.description,
                        style: AppStyles.subHeading),
                    const SizedBox(height: 10),
                    Text(
                      "Feels like: ${_currentWeather!.feelsLike.toStringAsFixed(1)} °C",
                      style: AppStyles.smallText,
                    ),
                    Text(
                      "Humidity: ${_currentWeather!.humidity}%",
                      style: AppStyles.smallText,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                padding: const EdgeInsets.symmetric(
                    horizontal: 40, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (_currentWeather != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ForecastScreen(city: _currentWeather!.cityName),
                    ),
                  );
                }
              },
              child: const Text(
                "View Forecast",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
