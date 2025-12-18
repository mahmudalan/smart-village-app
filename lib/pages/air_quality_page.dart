import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:smart_city/services/air_quality_service.dart';
import 'package:smart_city/services/notif_service.dart';
import 'package:smart_city/widget/air_pollutions.dart';
import 'package:smart_city/widget/air_quality_model.dart';
import 'package:smart_city/widget/information_index.dart';
import '../services/weather_service.dart';
import '../widget/weather_model.dart';

class AirQualityPage extends StatefulWidget {
  const AirQualityPage({super.key});

  @override
  State<AirQualityPage> createState() => _AirQualityPageState();
}

class _AirQualityPageState extends State<AirQualityPage> {
  final _weatherService =
      WeatherService('8f51e5d168b4b9ae22773e2d7218a2d7'); //api key
  final ValueNotifier<num> nilaiUdaraNotifier = ValueNotifier(0);
  final ValueNotifier<Map<String, dynamic>> statusUdaraNotifier =
      ValueNotifier({});
  final _airQualityService =
      AirQualityService('8f51e5d168b4b9ae22773e2d7218a2d7');
  final DatabaseReference _sensorDataRef =
      FirebaseDatabase.instance.ref('sensorData');
  Weather? _weather;
  AirQuality? _airQuality;
  bool _isLoading = true;

  _fetchWeather() async {
    try {
      LocationSettings locationSettings = const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      );

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );

      final weather = await _weatherService.getWeatherByCoordinates(
          position.latitude, position.longitude);
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  _fetchAirQuality() async {
    try {
      LocationSettings locationSettings = const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      );

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );

      final airQuality = await _airQualityService.getAirQualityByCoordinates(
          position.latitude, position.longitude);
      setState(() {
        _airQuality = airQuality;
        _isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    NotifService().initNotification();
    _fetchWeather();
    _fetchAirQuality();
    _listenToSensorData();
  }

  void _listenToSensorData() {
    // Listen to the 100 most recent entries and take the latest one
    _sensorDataRef.limitToLast(1).onValue.listen((event) {
      if (event.snapshot.exists) {
        try {
          final data = event.snapshot.value as Map<dynamic, dynamic>;

          // Get the first (and only) entry from the map
          final entry = data.entries.first.value as Map<dynamic, dynamic>;

          // Extract the airQuality value
          if (entry.containsKey('airQuality')) {
            final airQualityValue = (entry['airQuality'] as num);
            nilaiUdaraNotifier.value = airQualityValue;

            // Update status based on air quality value
            String kondisiUdara;
            Color colorUdara;
            String keterangan;
            String animationFile;

            if (airQualityValue < 50) {
              keterangan =
                  "The air quality around you is very good to breathe. Enjoy this fresh air and don't forget to continue to love and maintain our air quality.";
              kondisiUdara = 'VERY GOOD';
              colorUdara = const Color(0xff394867);
              animationFile = 'lib/assets/nature.json';
            } else if (airQualityValue >= 50 && airQualityValue < 100) {
              keterangan =
                  "The air quality around you is good enough to breathe. Enjoy this fresh air and don't forget to continue to love and maintain our air quality.";
              kondisiUdara = 'GOOD';
              colorUdara = Colors.green;
              animationFile = 'lib/assets/nature.json';
            } else if (airQualityValue >= 100 && airQualityValue < 200) {
              NotifService().showNotification(
                  title: "Air Quality is Moderate! ⚠️",
                  body:
                      "the air quality around you is sufficient. but there are quite a lot of dangerous air particles. wear a mask and keep the air around you clean.");
              keterangan =
                  "the air quality around you is sufficient. but there are quite a lot of dangerous air particles. wear a mask and keep the air around you clean.";
              kondisiUdara = 'MODERATE';
              colorUdara = Colors.yellowAccent;
              animationFile = 'lib/assets/smoke.json';
            } else if (airQualityValue >= 200 && airQualityValue < 300) {
              NotifService().showNotification(
                  title: "Air Quality is Bad! 💨",
                  body:
                      "The air quality around you is not good. There are many dangerous air particles. Use a mask and keep the air around you clean.");
              keterangan =
                  "The air quality around you is not good. There are many dangerous air particles. Use a mask and keep the air around you clean.";
              kondisiUdara = 'NOT GOOD';
              colorUdara = Colors.orange;
              animationFile = 'lib/assets/smoke.json';
            } else {
              NotifService().showNotification(
                  title: "Air Quality is Very Bad! ‼️",
                  body:
                      "the air quality around you is very bad. there are many dangerous air particles. wear a mask and keep the air around you clean.");
              keterangan =
                  "the air quality around you is very bad. there are many dangerous air particles. wear a mask and keep the air around you clean.";
              kondisiUdara = 'VERY BAD';
              colorUdara = Colors.red;
              animationFile = 'lib/assets/smoke.json';
            }

            // Update status notifier
            statusUdaraNotifier.value = {
              'keterangan': keterangan,
              'status': kondisiUdara,
              'color': colorUdara,
              'animation': animationFile
            };
          }
        } catch (e) {
          print('Error processing sensor data: $e');
        }
      }
    }, onError: (error) {
      print('Error listening to sensor data: $error');
    });
  }

  @override
  Widget build(BuildContext context) {
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xffF1F6F9),
        body: Center(
          child: Lottie.asset('lib/assets/loading.json',
              height: 110), // loading animation
        ),
      );
    }
    return SingleChildScrollView(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                color: white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                      decoration: BoxDecoration(
                        image: const DecorationImage(
                            image: AssetImage('lib/assets/nature.jpeg'),
                            fit: BoxFit.cover),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    darkNavy.withOpacity(0.2),
                                    darkNavy,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Air Quality',
                                        style: TextStyle(
                                            fontFamily: 'Louis',
                                            fontSize: 25,
                                            color: white,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(
                                        width: 8,
                                      ),
                                      Image.asset(
                                        'lib/assets/leaves.png',
                                        height: 30,
                                      )
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Image.asset('lib/assets/pin.png',
                                              height: 15, color: white),
                                          const SizedBox(width: 8),
                                          Text(
                                            _weather?.cityName ??
                                                "Loading City..",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: white,
                                                fontSize: 15,
                                                fontFamily: 'Louis'),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        DateFormat('dd MMMM yyyy')
                                            .format(DateTime.now()),
                                        style: TextStyle(
                                          fontFamily: 'Louis',
                                          color: white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    "You can see the overall air quality in the city of Depok in the following information:",
                                    textAlign: TextAlign.justify,
                                    style: TextStyle(
                                        color: white, fontFamily: 'Louis'),
                                  ),

                                  Divider(color: grey),
                                  const SizedBox(
                                    height: 10,
                                  ),

                                  //Kualitas udara berdasarkan partikel molekul
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      AirPollutions(
                                          name: 'CO',
                                          value: '${_airQuality?.carbon ?? 0}'),
                                      AirPollutions(
                                          name: 'NO',
                                          value:
                                              '${_airQuality?.nitrogenMonoxide ?? 0}'),
                                      AirPollutions(
                                          name: 'NO₂',
                                          value:
                                              '${_airQuality?.nitrogenDioxide ?? 0}'),
                                      AirPollutions(
                                          name: 'NH₃',
                                          value: '${_airQuality?.amonia ?? 0}'),
                                      AirPollutions(
                                          name: 'O₃',
                                          value: '${_airQuality?.ozon ?? 0}'),
                                      AirPollutions(
                                          name: 'SO₂',
                                          value:
                                              '${_airQuality?.sulfurDioxide ?? 0}'),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 15,
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        "source : openweathermap.com",
                                        style: TextStyle(
                                            color: grey, fontFamily: 'Louis'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )),
                  const SizedBox(
                    height: 15,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              'Air Quality is',
                              style: TextStyle(
                                  fontFamily: 'Louis',
                                  color: navy,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            ValueListenableBuilder<Map<String, dynamic>>(
                              valueListenable: statusUdaraNotifier,
                              builder: (context, statusUdara, child) {
                                final kondisiUdara =
                                    statusUdara['status'] ?? 'Loading...';
                                return Text(
                                  kondisiUdara,
                                  style: TextStyle(
                                      fontSize: 25,
                                      fontFamily: 'Louis',
                                      fontWeight: FontWeight.bold,
                                      color:
                                          darkNavy), // Gunakan animationFile dari statusSuhuNotifier
                                );
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: ValueListenableBuilder<Map<String, dynamic>>(
                      valueListenable: statusUdaraNotifier,
                      builder: (context, statusUdara, child) {
                        final keterangan = statusUdara['keterangan'];
                        return Text(
                          textAlign: TextAlign.justify,
                          keterangan,
                          style: TextStyle(fontFamily: 'Louis', color: grey),
                        );
                      },
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * (1 / 5) - 20,
                    height: 285,
                    child: ValueListenableBuilder<num>(
                      valueListenable: nilaiUdaraNotifier,
                      builder: (context, nilaiUdara, child) {
                        double progress =
                            (nilaiUdara / 500).clamp(0, 1).toDouble();

                        // Menentukan warna berdasarkan nilai udara
                        Color progressColor;
                        if (nilaiUdara <= 49) {
                          progressColor = const Color(0xff394867); // Biru
                        } else if (nilaiUdara <= 99) {
                          progressColor =
                              Colors.green.withOpacity(0.5); // Hijau
                        } else if (nilaiUdara <= 199) {
                          progressColor =
                              Colors.yellow.withOpacity(0.5); // Kuning
                        } else if (nilaiUdara <= 299) {
                          progressColor =
                              Colors.orange.withOpacity(0.5); // Oranye
                        } else {
                          progressColor = Colors.red.withOpacity(0.5); // Merah
                        }

                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  height: 265, // Tinggi tetap
                                  decoration: BoxDecoration(
                                    color: darkNavy,
                                    borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(20),
                                        topRight: Radius.circular(20)),
                                  ),
                                  child: Stack(
                                    alignment: Alignment.bottomCenter,
                                    children: [
                                      FractionallySizedBox(
                                        heightFactor: progress,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color:
                                                progressColor, // Warna yang sudah diatur
                                            borderRadius:
                                                const BorderRadius.only(
                                                    topLeft:
                                                        Radius.circular(20),
                                                    topRight:
                                                        Radius.circular(20)),
                                          ),
                                        ),
                                      ),
                                      CustomPaint(
                                        painter: _RulerLinesPainter(),
                                        size: const Size(
                                            50, 265), // Tetap tinggi statis
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  top: 240,
                                  child: Image.asset(
                                    'lib/assets/co2.png',
                                    height: 20,
                                    color: white,
                                  ),
                                ),
                              ],
                            ),
                            Stack(
                              children: [
                                // Container untuk darkNavy
                                Container(
                                  width: MediaQuery.of(context).size.width *
                                          (1 / 5) -
                                      20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: darkNavy, // Warna utama 100%
                                    borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(20),
                                      bottomRight: Radius.circular(20),
                                    ),
                                  ),
                                ),
                                // Container untuk progressColor
                                Container(
                                  width: MediaQuery.of(context).size.width *
                                          (1 / 5) -
                                      20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: progress <= 49
                                        ? progressColor // Jika nilaiUDara <= 49, gunakan progressColor penuh
                                        : progressColor.withOpacity(
                                            0.5), // Jika tidak, gunakan transparansi 50%
                                    borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(20),
                                      bottomRight: Radius.circular(20),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Container(
                    height: 285,
                    width: MediaQuery.of(context).size.width * (4 / 5) - 20,
                    margin: const EdgeInsets.only(left: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10),
                        Text(
                          'Current Air Quality',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Louis',
                            fontSize: 16,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ValueListenableBuilder<Map<String, dynamic>>(
                          valueListenable: statusUdaraNotifier,
                          builder: (context, statusUdara, child) {
                            final animationFile = statusUdara['animation'] ??
                                'lib/assets/loading.json';
                            return Lottie.asset(animationFile, height: 122.5);
                          },
                        ),
                        const SizedBox(height: 10),
                        ValueListenableBuilder<Map<String, dynamic>>(
                          valueListenable: statusUdaraNotifier,
                          builder: (context, statusUdara, child) {
                            return Text(
                              nilaiUdaraNotifier.value.toStringAsFixed(2),
                              style: TextStyle(
                                fontFamily: 'Louis',
                                color: navy,
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                        Text(
                          'Parts Per Million (PPM)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Louis',
                            fontSize: 16,
                            color: grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: grey,
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        'Air Quality Index (PPM) :',
                        style: TextStyle(
                            color: white,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Louis',
                            fontSize: 18),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InformationIndex(
                          index: 'VERY GOOD',
                          color: navy.withOpacity(0.5),
                          range: '0 - 49'),
                      InformationIndex(
                          index: 'GOOD',
                          color: Colors.green.withOpacity(0.5),
                          range: '50 - 99'),
                      InformationIndex(
                          index: 'MODERATE',
                          color: Colors.yellow.withOpacity(0.5),
                          range: '100 - 199'),
                      InformationIndex(
                          index: 'NOT GOOD',
                          color: Colors.orange.withOpacity(0.5),
                          range: '≥ 200'),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _RulerLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xffF1F6F9)
      ..strokeWidth = 2;

    double gap = size.height / 10; // Jarak antar garis
    for (int i = 0; i <= 10; i++) {
      double y = size.height - (i * gap); // Posisi y untuk setiap garis
      double lineLength =
          i % 2 == 0 ? 15 : 10; // Garis lebih panjang setiap 2 skala

      canvas.drawLine(
        Offset(0, y), // Sebelah kiri
        Offset(lineLength, y), // Sebelah kiri
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
