import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';
import 'forecast_screen.dart';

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
    _fetchWeatherByLocation(); // get weather at startup
  }

  Future<void> _fetchWeatherByLocation() async {
    setState(() => _isLoading = true);

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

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
      appBar: AppBar(
        title: const Text("Weather App"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔍 Search bar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    decoration: const InputDecoration(
                      hintText: "Enter city name",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    if (_cityController.text.isNotEmpty) {
                      _fetchWeatherByCity(_cityController.text);
                    }
                  },
                )
              ],
            ),
            const SizedBox(height: 20),

            // ⏳ Loader or Weather Card
            _isLoading
                ? const CircularProgressIndicator()
                : _currentWeather == null
                ? const Text("No weather data")
                : Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      _currentWeather!.cityName,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Image.network(
                      "https://openweathermap.org/img/wn/${_currentWeather!.icon}@2x.png",
                      height: 80,
                    ),
                    Text(
                      "${_currentWeather!.temperature.toStringAsFixed(1)} °C",
                      style: const TextStyle(
                          fontSize: 40, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _currentWeather!.description,
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Feels like: ${_currentWeather!.feelsLike.toStringAsFixed(1)} °C",
                    ),
                    Text("Humidity: ${_currentWeather!.humidity}%"),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 🔮 Forecast Button
            ElevatedButton(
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
              child: const Text("View Forecast"),
            ),
          ],
        ),
      ),
    );
  }
}
