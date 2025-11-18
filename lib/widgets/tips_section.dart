import 'package:flutter/material.dart';

class TipsSection extends StatelessWidget {
  final String mainCondition;
  final double temperature;
  final int humidity;

  const TipsSection({super.key, required this.mainCondition, required this.temperature, required this.humidity});

  String _getTip() {
    switch (mainCondition.toLowerCase()) {
      case 'clear':
        if (temperature > 25) {
          return 'Sunny and warm! Great day for a swim. Don\'t forget sunscreen!';
        } else if (temperature > 15) {
          return 'Perfect weather for jogging or a bike ride.';
        } else {
          return 'It\'s a clear day, but a bit cool. A light jacket is a good idea.';
        }
      case 'clouds':
        if (temperature > 15) {
          return 'A bit cloudy, but still a good day for outdoor activities.';
        } else {
          return 'It might be a bit gloomy. A great day to visit a museum or cafe.';
        }
      case 'rain':
        return 'It\'s raining. A perfect day to stay in and watch a movie. Or, if you must go out, don\'t forget your umbrella!';
      case 'thunderstorm':
        return 'Thunderstorm alert! Stay indoors and stay safe.';
      default:
        if (humidity > 75) {
          return 'High humidity today. Avoid strenuous outdoor activities.';
        }
        return 'Check the weather details before planning your day.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Text(
        _getTip(),
        style: const TextStyle(color: Colors.white, fontSize: 16),
        textAlign: TextAlign.center,
      ),
    );
  }
}
