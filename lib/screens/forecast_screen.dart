import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';
import 'package:intl/intl.dart';

class ForecastScreen extends StatefulWidget {
  final String city;

  const ForecastScreen({super.key, required this.city});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  final WeatherService _weatherService = WeatherService();
  List<Weather> _forecast = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchForecast();
  }

  Future<void> _fetchForecast() async {
    setState(() => _isLoading = true);
    final forecast = await _weatherService.getForecastByCity(widget.city);

    setState(() {
      _forecast = forecast;
      _isLoading = false;
    });
  }

  String _formatDate(String dateTime) {
    DateTime dt = DateTime.parse(dateTime);
    return DateFormat('EEE, d MMM HH:mm').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.city} Forecast"),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _forecast.isEmpty
          ? const Center(child: Text("No forecast data available"))
          : ListView.builder(
        itemCount: _forecast.length,
        itemBuilder: (context, index) {
          final weather = _forecast[index];
          final dt = DateTime.now()
              .add(Duration(hours: index * 3)); // approximate time

          return Card(
            margin:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: Image.network(
                "https://openweathermap.org/img/wn/${weather.icon}@2x.png",
                width: 50,
                height: 50,
              ),
              title: Text(
                  "${weather.temperature.toStringAsFixed(1)} °C"),
              subtitle: Text(weather.description),
              trailing: Text(
                DateFormat('EEE, d MMM HH:mm').format(dt),
              ),
            ),
          );
        },
      ),
    );
  }
}
