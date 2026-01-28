import 'package:flutter/material.dart';
import 'package:flutter_application_1/weather_card.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 243,
      width: double.infinity,
      decoration:  BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: ClipRRect(
        borderRadius:  BorderRadius.vertical(top: Radius.circular(40)),
        child: Stack(
          children: [
            Image.asset(
              'assets/images/forest.png',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),

            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.30),
                    Colors.white.withOpacity(0.10),
                  ],
                ),
              ),
            ),

            Padding(
              padding:  EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Hourly Forecast",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(onPressed: () {
                        Navigator.pop(context);
                      }, icon: 
                      const Icon(Icons.close, color: Colors.white),),
                    ],
                  ),

                 SizedBox(height: 10),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        hourCard(
                          time: "12 AM",
                          temp: "19°",
                          active: true,
                      
                        ),
                        hourCard(time: "2 AM", temp: "18°", ),

                        hourCard(time: "4 AM", temp: "18°", ),
                        hourCard(time: "6 AM", temp: "20°", ),
                        hourCard(time: "8 AM", temp: "22°", ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.location_on, color: Colors.white),
                      IconButton(  
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => WeatherCard(),
                            )
                          );
                        },
                        icon: Icon(Icons.menu, color: Colors.white),
                      ), 
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget hourCard({
  required String time,
  required String temp,
  bool active = false,

}) {
  return  Container(
      margin:  EdgeInsets.only(right: 14),
      padding:  EdgeInsets.all(14),
      width: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: active
            ?  LinearGradient(
                colors: [
                  Color.fromARGB(255, 248, 25, 44),
                  Color.fromARGB(255, 26, 15, 1),
                ],
              )
            : LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.25),
                  Colors.white.withOpacity(0.05),
                ],
              ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            time,
            style:  TextStyle(color: Colors.white70, fontSize: 12),
          ),

          Icon(Icons.cloud, color: Colors.white),
          Text(
            temp,
            style:  TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    
  );
}
