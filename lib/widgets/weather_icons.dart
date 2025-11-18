import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class WeatherIcon extends StatelessWidget {
  final String condition;

  const WeatherIcon({super.key, required this.condition});

  String _getAssetForCondition(String condition) {
    switch (condition.toLowerCase()) {
      case 'clouds':
        return 'assets/cloudy.json';
      case 'rain':
        return 'assets/rainy.json';
      case 'clear':
        return 'assets/sunny.json';
      case 'thunderstorm':
        return 'assets/thunder.json';
      default:
        return 'assets/sunny.json';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      _getAssetForCondition(condition),
      width: 150,
      height: 150,
    );
  }
}
