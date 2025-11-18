class Forecast {
  final DateTime time;
  final double temperature;
  final String description;
  final String mainCondition;
  final int humidity;

  Forecast({
    required this.time,
    required this.temperature,
    required this.description,
    required this.mainCondition,
    required this.humidity,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    return Forecast(
      time: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      temperature: json['main']['temp'].toDouble(),
      description: json['weather'][0]['description'],
      mainCondition: json['weather'][0]['main'],
      humidity: json['main']['humidity'],
    );
  }
}
