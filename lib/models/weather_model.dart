class Weather {
  final String cityName;
  final double temperature;
  final String description;
  final String icon;
  final double feelsLike;
  final int humidity;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.feelsLike,
    required this.humidity,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json["name"],
      temperature: (json["main"]["temp"] as num).toDouble(),
      description: json["weather"][0]["description"],
      icon: json["weather"][0]["icon"],
      feelsLike: (json["main"]["feels_like"] as num).toDouble(),
      humidity: json["main"]["humidity"],
    );
  }
}
