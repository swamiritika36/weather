import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  final TextEditingController _searchController = TextEditingController();

  String selectedCity = '';
  int? temp;
  int? high;
  int? low;
  String description = '';

  void fetchWeatherByCity(String city) async {
    const apiKey = "13cdc329431af2df6dafc6c84ffe51f1";

    final url =
        'https://api.openweathermap.org/data/2.5/weather'
        '?q=$city&units=metric&appid=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("City not found ❌")));
      return;
    }

    final data = json.decode(response.body);

    if (!mounted) return;

    setState(() {
      selectedCity = data['name'];
      temp = (data['main']['temp'] as num).round();
      high = (data['main']['temp_max'] as num).round();
      low = (data['main']['temp_min'] as num).round();
      description = data['weather'][0]['main'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/forest.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: Colors.white70),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          style: TextStyle(color: Colors.white),
                          textInputAction: TextInputAction.search,
                          onSubmitted: (value) {
                            if (value.isNotEmpty) {
                              fetchWeatherByCity(value.trim());
                            }
                          },
                          decoration: InputDecoration(
                            hintText: "Search city",
                            hintStyle: TextStyle(color: Colors.white54),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (temp != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: _weatherCard(
                      city: selectedCity,
                      temp: temp!,
                      high: high!,
                      low: low!,
                      description: description,
                    ),
                  ),

                SizedBox(height: 24),
                
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _weatherCard({
  required String city,
  required int temp,
  required int high,
  required int low,
  required String description,
}) {
  return Container(
    width: 250,
    margin: const EdgeInsets.only(right: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      image: DecorationImage(
        image: AssetImage('assets/images/home.png'),
        fit: BoxFit.cover,
      ),
    ),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          city,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "$temp°",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        SizedBox(height: 8),

        Text(
          description,
          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("H: $high°", style: const TextStyle(color: Colors.white70)),
            Text("L: $low°", style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ],
    ),
  );
}
