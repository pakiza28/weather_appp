import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:weather_app/models/forecast_model.dart';
import 'package:weather_app/services/weather_services.dart';
import 'package:intl/intl.dart';

class StatisticsScreen extends StatefulWidget {
  final String cityName;

  const StatisticsScreen({super.key, required this.cityName});

  @override
  _StatisticsScreenState createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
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
        title: Text('${widget.cityName} Statistics'),
      ),
      body: FutureBuilder<List<Forecast>>(
        future: _forecastFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final forecasts = _getFiveDayForecast(snapshot.data!);
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Temperature Trend (Next 5 Days)',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 200,
                      child: LineChart(_buildTemperatureChart(forecasts)),
                    ),
                    const SizedBox(height: 40),
                    Text(
                      'Humidity Variation (Next 5 Days)',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 200,
                      child: BarChart(_buildHumidityChart(forecasts)),
                    ),
                  ],
                ),
              ),
            );
          } else {
            return const Center(child: Text('No statistics data available'));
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
      if (!uniqueDays.contains(day) && fiveDayForecast.length < 5) {
        fiveDayForecast.add(forecast);
        uniqueDays.add(day);
      }
    }
    return fiveDayForecast;
  }

  LineChartData _buildTemperatureChart(List<Forecast> forecasts) {
    final spots = <FlSpot>[];
    for (int i = 0; i < forecasts.length; i++) {
      spots.add(FlSpot(i.toDouble(), forecasts[i].temperature));
    }

    return LineChartData(
      gridData: FlGridData(show: false),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= 0 && index < forecasts.length) {
                return Text(DateFormat.E().format(forecasts[index].time));
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: true),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          barWidth: 4,
          isStrokeCapRound: true,
          belowBarData: BarAreaData(show: false),
        ),
      ],
    );
  }

  BarChartData _buildHumidityChart(List<Forecast> forecasts) {
    final barGroups = <BarChartGroupData>[];
    for (int i = 0; i < forecasts.length; i++) {
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
                toY: forecasts[i].humidity.toDouble(), width: 16)
          ],
        ),
      );
    }

    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      barGroups: barGroups,
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= 0 && index < forecasts.length) {
                return Text(DateFormat.E().format(forecasts[index].time));
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
    );
  }
}
