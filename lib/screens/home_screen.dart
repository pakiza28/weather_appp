import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/providers/settings_provider.dart';
import 'package:weather_app/screens/forecast_screen.dart';
import 'package:weather_app/screens/settings_screen.dart';
import 'package:weather_app/screens/statistics_screen.dart';
import 'package:weather_app/services/weather_services.dart';
import 'package:weather_app/widgets/tips_section.dart';
import 'package:weather_app/widgets/weather_icons.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _cityNameController = TextEditingController();
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  bool _isLoading = false;
  bool _showTips = false;
  Weather? _weather;
  bool _speechEnabled = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _getWeatherForCurrentLocation();
  }

  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
    setState(() {});
  }

  void _startListening() async {
    await _speechToText.listen(onResult: (result) {
      _cityNameController.text = result.recognizedWords;
    });
    setState(() {});
  }

  void _stopListening() async {
    await _speechToText.stop();
    setState(() {});
  }

  Future<void> _speak(String text) async {
    await _flutterTts.speak(text);
  }

  Future<void> _getWeather({String? cityName}) async {
    final city = cityName ?? _cityNameController.text;
    if (city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a city name'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _showTips = false; // Hide tips when fetching new weather
    });

    try {
      final weather = await _weatherService.fetchWeather(city);
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
      final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
      final temperature = _formatTemperature(weather.temperature, settingsProvider.unit);
      _speak('The weather in ${_weather!.cityName} is ${_weather!.description} with a temperature of $temperature.');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error fetching weather data'),
        ),
      );
    }
  }

  Future<void> _getWeatherForCurrentLocation() async {
    try {
      final cityName = await _weatherService.getCityFromGps();
      _getWeather(cityName: cityName);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  LinearGradient _getGradient() {
    if (_weather == null) {
      return const LinearGradient(
        colors: [Colors.blue, Color.fromARGB(255, 10, 50, 150)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }
    switch (_weather!.mainCondition.toLowerCase()) {
      case 'clouds':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return const LinearGradient(
          colors: [Colors.grey, Colors.blueGrey],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return const LinearGradient(
          colors: [Color(0xFF4c5c68), Color(0xFF243447)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'thunderstorm':
        return const LinearGradient(
          colors: [Color(0xFF2c3e50), Color(0xFF000000)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'clear':
      default:
        return const LinearGradient(
          colors: [Colors.blue, Color.fromARGB(255, 10, 50, 150)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
    }
  }

  String _formatTemperature(double temp, TemperatureUnit unit) {
    if (unit == TemperatureUnit.fahrenheit) {
      return '${(temp * 9 / 5 + 32).round()}°F';
    }
    return '${temp.round()}°C';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: _getGradient(),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cityNameController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Enter City Name',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(_speechToText.isNotListening ? Icons.mic_off : Icons.mic, color: Colors.white),
                        onPressed: _speechToText.isNotListening ? _startListening : _stopListening,
                      ),
                      IconButton(
                        icon: const Icon(Icons.location_on, color: Colors.white),
                        onPressed: _getWeatherForCurrentLocation,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => _getWeather(),
                    child: const Text('Get Weather'),
                  ),
                  const SizedBox(height: 30),
                  if (_isLoading)
                    const CircularProgressIndicator(color: Colors.white)
                  else if (_weather != null)
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _weather!.cityName,
                              style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                            IconButton(
                              icon: const Icon(Icons.volume_up, color: Colors.white),
                              onPressed: () {
                                final temperature = _formatTemperature(_weather!.temperature, settingsProvider.unit);
                                _speak('The weather in ${_weather!.cityName} is ${_weather!.description} with a temperature of $temperature.');
                              },
                            ),
                          ],
                        ),
                        WeatherIcon(condition: _weather!.mainCondition),
                        Text(
                          _formatTemperature(_weather!.temperature, settingsProvider.unit),
                          style: const TextStyle(fontSize: 48, color: Colors.white),
                        ),
                        Text(
                          _weather!.description,
                          style: const TextStyle(fontSize: 24, color: Colors.white),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Column(
                              children: [
                                const Text('Humidity', style: TextStyle(color: Colors.white)),
                                Text('${_weather!.humidity}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Column(
                              children: [
                                const Text('Wind Speed', style: TextStyle(color: Colors.white)),
                                Text('${_weather!.windSpeed} m/s', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ForecastScreen(cityName: _weather!.cityName),
                                  ),
                                );
                              },
                              child: const Text('View Forecast'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _showTips = !_showTips;
                                });
                              },
                              child: Text(_showTips ? 'Hide Tips' : 'Show Tips'),
                            ),
                             ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        StatisticsScreen(cityName: _weather!.cityName),
                                  ),
                                );
                              },
                              child: const Text('View Statistics'),
                            ),
                          ],
                        ),
                        if (_showTips)
                          Padding(
                            padding: const EdgeInsets.only(top: 20.0),
                            child: TipsSection(mainCondition: _weather!.mainCondition, temperature: _weather!.temperature, humidity: _weather!.humidity),
                          ),
                      ],
                    )
                  else
                    const Text(
                      'Enter a city to get the weather',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
