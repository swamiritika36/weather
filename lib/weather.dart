import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_application_1/glass_panel.dart';

import 'package:geocoding/geocoding.dart' hide Location;
import 'package:geolocator/geolocator.dart';

class Weather extends StatefulWidget {
  const Weather({super.key});

  @override
  State<Weather> createState() => _WeatherState();
}

class _WeatherState extends State<Weather> {
  String cityName = 'Fetching...';
  double? temperature;
  String weatherCondition = '';

  List<Forecast> forecasts = [];

  @override
  void initState() {
    super.initState();
    getCurrentCity();
  }

  void getWeather(double lat, double lon) async {
    const apiKey = "13cdc329431af2df6dafc6c84ffe51f1";

    final url =
        'https://api.openweathermap.org/data/2.5/weather'
        '?lat=$lat&lon=$lon&units=metric&appid=$apiKey';

    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    if (!mounted) return;

    setState(() {
      temperature = (data['main']['temp'] as num).toDouble();
      weatherCondition = data['weather'][0]['main'];
    });
  }

  void getForecast(double lat, double lon) async {
    const apiKey = "13cdc329431af2df6dafc6c84ffe51f1";

    final url =
        'https://api.openweathermap.org/data/2.5/forecast'
        '?lat=$lat&lon=$lon&units=metric&appid=$apiKey';

    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    if (!mounted) return;

    List list = data['list'];

    setState(() {
      forecasts = list.take(4).map<Forecast>((item) {
        final date = DateTime.parse(item['dt_txt']);

        return Forecast(
          time: '${date.hour}:00',
          temp: (item['main']['temp'] as num).round(),
          condition: item['weather'][0]['main'],
        );
      }).toList();
    });
  }

  void getCurrentCity() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return;

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    getWeather(position.latitude, position.longitude);
    getForecast(position.latitude, position.longitude);

    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    setState(() {
      cityName =
          placemarks.first.locality ??
          placemarks.first.subAdministrativeArea ??
          'Unknown';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  cityName,
                  style: const TextStyle(color: Colors.white, fontSize: 22),
                ),
                const SizedBox(height: 20),

                Text(
                  temperature == null ? '--°' : '${temperature!.round()}°',
                  style: const TextStyle(color: Colors.white, fontSize: 40),
                ),

                const SizedBox(height: 30),
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Image.asset(
                        'assets/images/home.png',
                        width: 450,
                        fit: BoxFit.cover,
                      ),
                    ),

                    Positioned(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: LinearGradient(
                            colors: [
                              // ignore: deprecated_member_use
                              Colors.white.withOpacity(0.25),
                              // ignore: deprecated_member_use
                              Colors.white.withOpacity(0.05),
                            ],
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Text(
                                  "Today Forecast",
                                  style: TextStyle(color: Colors.white),
                                ),
                                Icon(Icons.more_horiz, color: Colors.white),
                              ],
                            ),
                            SizedBox(height: 35),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: forecasts
                                  .map(
                                    (f) => forecastItem(
                                      time: f.time,
                                      temp: '${f.temp}°',
                                      condition: f.condition,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                Spacer(),

                Center(
                  child: FloatingActionButton(
                    backgroundColor: const Color.fromARGB(255, 70, 16, 12),
                    child: const Icon(Icons.add, color: Colors.white, size: 30),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        isScrollControlled: true,
                        builder: (_) => const GlassPanel(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Forecast {
  final String time;
  final int temp;
  final String condition;

  Forecast({required this.time, required this.temp, required this.condition});
}

Widget forecastItem({
  required String time,
  required String temp,
  required String condition,
}) {
  final c = condition.toLowerCase();

  IconData icon;
  if (c.contains('clear')) {
    icon = Icons.wb_sunny;
  } else if (c.contains('rain')) {
    icon = Icons.beach_access;
  } else {
    icon = Icons.cloud;
  }

  return Column(
    children: [
      Text(time, style: const TextStyle(color: Colors.white70)),
      const SizedBox(height: 8),
      Icon(icon, color: Colors.white),
      const SizedBox(height: 8),
      Text(temp, style: const TextStyle(color: Colors.white)),
    ],
  );
}
