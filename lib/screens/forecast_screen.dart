import 'package:flutter/material.dart';
import 'package:weather_app/models/forecast_model.dart';
import 'package:weather_app/services/weather_services.dart';
import 'package:weather_app/widgets/forecast_card.dart';

class ForecastScreen extends StatefulWidget {
  final String cityName;

  const ForecastScreen({super.key, required this.cityName});

  @override
  _ForecastScreenState createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  final WeatherService _weatherService = WeatherService();
  late Future<List<Forecast>> _forecastFuture;

  @override
  void initState() {
    super.initState();
    _forecastFuture = _weatherService.fetchForecast(widget.cityName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.cityName} Forecast'),
      ),
      body: FutureBuilder<List<Forecast>>(
        future: _forecastFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final forecasts = snapshot.data!;
            final hourlyForecasts = forecasts.take(8).toList(); // First 8 forecasts for hourly
            final fiveDayForecast = _getFiveDayForecast(forecasts);

            return Column(
              children: [
                const Text('Hourly Forecast', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: hourlyForecasts.length,
                    itemBuilder: (context, index) {
                      return ForecastCard(forecast: hourlyForecasts[index]);
                    },
                  ),
                ),
                const SizedBox(height: 20),
                const Text('5-Day Forecast', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Expanded(
                  child: ListView.builder(
                    itemCount: fiveDayForecast.length,
                    itemBuilder: (context, index) {
                      return ForecastCard(forecast: fiveDayForecast[index]);
                    },
                  ),
                ),
              ],
            );
          } else {
            return const Center(child: Text('No forecast data available'));
          }
        },
      ),
    );
  }

  List<Forecast> _getFiveDayForecast(List<Forecast> forecasts) {
    final fiveDayForecast = <Forecast>[];
    final uniqueDays = <String>{};

    for (final forecast in forecasts) {
      final day = forecast.time.day.toString();
      if (!uniqueDays.contains(day)) {
        fiveDayForecast.add(forecast);
        uniqueDays.add(day);
      }
    }

    return fiveDayForecast;
  }
}
