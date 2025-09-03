import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("${widget.city} Forecast"),
        backgroundColor: AppColors.primary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _forecast.isEmpty
          ? const Center(child: Text("No forecast data", style: AppStyles.subHeading))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _forecast.length,
        itemBuilder: (context, index) {
          final weather = _forecast[index];
          final dt = DateTime.now().add(Duration(hours: index * 3));

          return Card(
            color: AppColors.cardBackground,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            margin: const EdgeInsets.symmetric(vertical: 8),
            elevation: 3,
            child: ListTile(
              leading: Image.network(
                "https://openweathermap.org/img/wn/${weather.icon}@2x.png",
                width: 50,
                height: 50,
              ),
              title: Text(
                "${weather.temperature.toStringAsFixed(1)} °C",
                style: AppStyles.temperature,
              ),
              subtitle: Text(weather.description, style: AppStyles.subHeading),
              trailing: Text(
                DateFormat('EEE, d MMM HH:mm').format(dt),
                style: AppStyles.smallText,
              ),
            ),
          );
        },
      ),
    );
  }
}
