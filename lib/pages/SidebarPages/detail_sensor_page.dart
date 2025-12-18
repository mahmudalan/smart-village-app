import 'package:flutter/material.dart';
import 'package:smart_city/widget/sensor_model.dart';

class DetailSensorPage extends StatefulWidget {
  final SensorModel sensordata;
  const DetailSensorPage({super.key, required this.sensordata});

  @override
  State<DetailSensorPage> createState() => _DetailSensorPageState();
}

class _DetailSensorPageState extends State<DetailSensorPage> {
  @override
  Widget build(BuildContext context) {
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);
    return Scaffold(
      backgroundColor: white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        iconTheme: IconThemeData(color: navy),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            height: 300,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(widget.sensordata.imagePath),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      widget.sensordata.nameSensor,
                      style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Louis',
                        fontSize: 25
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10,),
                Text(
                  textAlign: TextAlign.justify,
                  widget.sensordata.descSensor,
                  style: TextStyle(
                    color: navy,
                    fontFamily: 'Louis',
                  )
                ),
                const SizedBox(height: 10,),
                Text(
                    textAlign: TextAlign.justify,
                    widget.sensordata.funcSensor,
                    style: TextStyle(
                      color: navy,
                      fontFamily: 'Louis',
                    )
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

