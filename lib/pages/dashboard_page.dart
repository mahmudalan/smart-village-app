import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/weather_service.dart';
import '../widget/weather_model.dart';

class TempHumidPage extends StatefulWidget {
  const TempHumidPage({
    super.key,
  });

  @override
  State<TempHumidPage> createState() => _TempHumidPageState();
}

class _TempHumidPageState extends State<TempHumidPage> {
  final ValueNotifier<num> nilaiSuhuNotifier = ValueNotifier(0);
  final ValueNotifier<num> nilaiKelembabanNotifier = ValueNotifier(0);
  final ValueNotifier<String> fahrenheitNotifier = ValueNotifier('');
  final ValueNotifier<String> kelvinNotifier = ValueNotifier('');
  final ValueNotifier<String> reamurNotifier = ValueNotifier('');
  final ValueNotifier<Map<String, dynamic>> statusSuhuNotifier =
      ValueNotifier({});
  final ValueNotifier<Map<String, dynamic>> statusKelembabanNotifier =
      ValueNotifier({});
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  final _weatherService =
      WeatherService('8f51e5d168b4b9ae22773e2d7218a2d7'); //api key
  Weather? _weather;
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

  void _setupSensorDataListener() {
    final ref = _database.ref('sensorData');

    // Listen for the latest value
    ref.orderByChild('timestampMillis').limitToLast(1).onValue.listen((event) {
      if (event.snapshot.exists) {
        final Map<dynamic, dynamic> values =
            event.snapshot.value as Map<dynamic, dynamic>;

        // Extract the last value
        final latestEntry = values.entries.first.value;

        // Update temperature value and conversions
        final temperature = (latestEntry['temperature'] as num);
        nilaiSuhuNotifier.value = temperature;

        // Calculate conversions
        fahrenheitNotifier.value =
            (((9 * temperature) / 5) + 32).toStringAsFixed(1);
        kelvinNotifier.value = (temperature + 273).toStringAsFixed(1);
        reamurNotifier.value = ((4 * temperature) / 5).toStringAsFixed(1);

        // Update humidity value
        final humidity = (latestEntry['humidity'] as num);
        nilaiKelembabanNotifier.value = humidity;

        // Update temperature status
        String statusSuhu;
        Color colorsuhu;
        String animationFile;
        if (temperature < 30) {
          statusSuhu = 'Cool';
          colorsuhu = const Color(0xff212A3E);
          animationFile = 'lib/assets/cool.json';
        } else if (temperature >= 30 && temperature <= 35) {
          statusSuhu = 'Ideal';
          colorsuhu = const Color(0xff394867);
          animationFile = 'lib/assets/hot.json';
        } else {
          statusSuhu = 'Hot';
          colorsuhu = Colors.red;
          animationFile = 'lib/assets/hot.json';
        }
        statusSuhuNotifier.value = {
          'status': statusSuhu,
          'color': colorsuhu,
          'animation': animationFile
        };

        // Update humidity status
        String statusKelembaban;
        Color colorkelembaban;
        String animationFileHumidity;
        if (humidity < 60) {
          statusKelembaban = 'Dry';
          colorkelembaban = Colors.brown;
          animationFileHumidity = 'lib/assets/dry.json';
        } else {
          statusKelembaban = 'Humid';
          colorkelembaban = Colors.blueAccent;
          animationFileHumidity = 'lib/assets/wet.json';
        }
        statusKelembabanNotifier.value = {
          'status': statusKelembaban,
          'color': colorkelembaban,
          'animation': animationFileHumidity
        };
      }
    });
  }

  String getWeatherBackground(String? mainCondition) {
    if (mainCondition == null) return 'lib/assets/sunny day.jpeg';

    // Get the current hour to determine day or night
    final now = DateTime.now();
    final hour = now.hour;
    final isDaytime = hour >= 6 && hour < 18;

    switch (mainCondition.toLowerCase()) {
      case 'clouds':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return isDaytime
            ? 'lib/assets/clouds day.jpeg'
            : 'lib/assets/clouds night.jpeg';
      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return isDaytime
            ? 'lib/assets/rain day.jpeg'
            : 'lib/assets/rain night.jpeg';
      case 'thunderstorm':
        return isDaytime
            ? 'lib/assets/thunder day.jpeg'
            : 'lib/assets/thunder night.jpeg';
      case 'clear':
        return isDaytime
            ? 'lib/assets/sunny day.jpeg'
            : 'lib/assets/clear night.jpeg';
      default:
        return isDaytime
            ? 'lib/assets/sunny day.jpeg'
            : 'lib/assets/clear night.jpeg';
    }
  }

  String getWeatherAnimation(String? mainCondition) {
    if (mainCondition == null) return 'lib/assets/sunny.json'; //default
    switch (mainCondition.toLowerCase()) {
      case 'clouds':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return 'lib/assets/cloud.json';
      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return 'lib/assets/rain.json';
      case 'thunderstorm':
        return 'lib/assets/thunder.json';
      case 'clear':
        return 'lib/assets/sunny.json';
      default:
        return 'lib/assets/sunny.json';
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchWeather();
    _setupSensorDataListener();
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
          child: Lottie.asset('lib/assets/loading.json', height: 110),// loading animation
        ),
      );
    }
    return SingleChildScrollView(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
                image: DecorationImage(
                  image:
                      AssetImage(getWeatherBackground(_weather?.mainCondition)),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            darkNavy.withOpacity(0.3),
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
                                'Weather',
                                style: TextStyle(
                                    fontFamily: 'Louis',
                                    fontSize: 25,
                                    color: grey,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Image.asset('lib/assets/pin.png',
                                      height: 15, color: white),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  Text(
                                    textAlign: TextAlign.justify,
                                    _weather?.cityName ?? "Loading City..",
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
                                  color: grey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Lottie.asset(
                                getWeatherAnimation(_weather?.mainCondition),
                                height: 100,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${_weather?.temperature.round()}°C',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 60,
                                      fontFamily: 'Louis',
                                      color: grey,
                                    ),
                                  ),
                                  Text(
                                    'Feels like : ${_weather?.feelslike.round()}°C',
                                    style: TextStyle(
                                        color: white, fontFamily: 'Louis'),
                                  ),
                                  Text(
                                    _weather?.mainCondition ?? "",
                                    style: TextStyle(
                                        color: white,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Louis'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Image.asset('lib/assets/storm.png',
                                      height: 15, color: white),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${_weather?.windSpeed ?? 0} m/s',
                                    style: TextStyle(
                                      fontFamily: 'Louis',
                                      color: grey,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Image.asset('lib/assets/humidity.png',
                                      height: 15, color: white),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${_weather?.humidity ?? 0} %',
                                    style: TextStyle(
                                      fontFamily: 'Louis',
                                      color: grey,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Image.asset('lib/assets/air.png',
                                      height: 15, color: white),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${_weather?.pressure ?? 0} hPa',
                                    style: TextStyle(
                                      fontFamily: 'Louis',
                                      color: grey,
                                    ),
                                  ),
                                ],
                              ),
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
                                style:
                                    TextStyle(color: grey, fontFamily: 'Louis'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 15),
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
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'Temperature',
                        style: TextStyle(
                            fontFamily: 'Louis',
                            fontSize: 25,
                            color: white,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'The following temperature values are data taken from the DHT22 sensor around your residential area.',
                      style: TextStyle(fontFamily: 'Louis', color: white),
                      textAlign: TextAlign.justify,
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: white,
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            Text(
                              'Current Temperature:',
                              style: TextStyle(
                                  color: navy,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  fontFamily: 'Louis'),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            ValueListenableBuilder<Map<String, dynamic>>(
                              valueListenable: statusSuhuNotifier,
                              builder: (context, statusSuhu, child) {
                                final color = statusSuhu['color'] ??
                                    Colors
                                        .black; // Default jika data belum tersedia
                                return Text(
                                  '${nilaiSuhuNotifier.value}',
                                  style: TextStyle(
                                    fontFamily: 'Louis',
                                    color: color,
                                    fontSize: 70,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Text(
                              'Celcius (°C)',
                              style: TextStyle(
                                  color: navy,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  fontFamily: 'Louis'),
                            ),
                            ValueListenableBuilder<Map<String, dynamic>>(
                              valueListenable: statusSuhuNotifier,
                              builder: (context, statusSuhu, child) {
                                final status = statusSuhu['status'] ??
                                    'Loading...'; // Default jika data belum tersedia
                                return Text(
                                  'Status : $status',
                                  style: TextStyle(
                                    fontFamily: 'Louis',
                                    color:
                                        navy, // Gunakan warna dari statusSuhuNotifier
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        ValueListenableBuilder<Map<String, dynamic>>(
                          valueListenable: statusSuhuNotifier,
                          builder: (context, statusSuhu, child) {
                            final animationFile = statusSuhu['animation'] ??
                                'lib/assets/loading.json';
                            return Lottie.asset(animationFile,
                                height:
                                    110 // Gunakan animationFile dari statusSuhuNotifier
                                );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Container(
                        width: 75,
                        decoration: BoxDecoration(
                          color: navy,
                          borderRadius: BorderRadius.circular(25),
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
                                height: 55,
                                width: 55,
                                decoration: BoxDecoration(
                                  color: darkNavy,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                margin: const EdgeInsets.all(5),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Image.asset(
                                    'lib/assets/termo.png',
                                    color: grey,
                                  ),
                                )),
                            const SizedBox(
                              height: 5,
                            ),
                            ValueListenableBuilder<dynamic>(
                              valueListenable: nilaiSuhuNotifier,
                              builder: (context, nilaiSuhu, child) {
                                return Text(
                                  '${nilaiSuhu ?? 'Loading...'}°',
                                  style: TextStyle(
                                      fontFamily: 'Louis',
                                      color: white,
                                      fontWeight: FontWeight.bold),
                                );
                              },
                            ),
                            Text(
                              'Celcius',
                              style: TextStyle(
                                fontFamily: 'Louis',
                                color: white,
                              ),
                            ),
                            const SizedBox(
                              height: 15,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 75,
                        decoration: BoxDecoration(
                          color: navy,
                          borderRadius: BorderRadius.circular(25),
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
                                height: 55,
                                width: 55,
                                decoration: BoxDecoration(
                                  color: darkNavy,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                margin: const EdgeInsets.all(5),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Image.asset(
                                    'lib/assets/termo.png',
                                    color: grey,
                                  ),
                                )),
                            const SizedBox(
                              height: 5,
                            ),
                            ValueListenableBuilder<String>(
                              valueListenable: reamurNotifier,
                              builder: (context, reamur, child) {
                                return Text(
                                  '$reamur°',
                                  style: TextStyle(
                                      fontFamily: 'Louis',
                                      color: white,
                                      fontWeight: FontWeight.bold),
                                );
                              },
                            ),
                            Text(
                              'Reamur',
                              style: TextStyle(
                                fontFamily: 'Louis',
                                color: white,
                              ),
                            ),
                            const SizedBox(
                              height: 15,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 75,
                        decoration: BoxDecoration(
                          color: navy,
                          borderRadius: BorderRadius.circular(25),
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
                                height: 55,
                                width: 55,
                                decoration: BoxDecoration(
                                  color: darkNavy,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                margin: const EdgeInsets.all(5),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Image.asset(
                                    'lib/assets/termo.png',
                                    color: grey,
                                  ),
                                )),
                            const SizedBox(
                              height: 5,
                            ),
                            ValueListenableBuilder<String>(
                              valueListenable: fahrenheitNotifier,
                              builder: (context, fahrenheit, child) {
                                return Text(
                                  '$fahrenheit°',
                                  style: TextStyle(
                                      fontFamily: 'Louis',
                                      color: white,
                                      fontWeight: FontWeight.bold),
                                );
                              },
                            ),
                            Text(
                              'Fahrenheit',
                              style: TextStyle(
                                fontFamily: 'Louis',
                                color: white,
                              ),
                            ),
                            const SizedBox(
                              height: 15,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 75,
                        decoration: BoxDecoration(
                          color: navy,
                          borderRadius: BorderRadius.circular(25),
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
                                height: 55,
                                width: 55,
                                decoration: BoxDecoration(
                                  color: darkNavy,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                margin: const EdgeInsets.all(5),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Image.asset(
                                    'lib/assets/termo.png',
                                    color: grey,
                                  ),
                                )),
                            const SizedBox(
                              height: 5,
                            ),
                            ValueListenableBuilder<String>(
                              valueListenable: kelvinNotifier,
                              builder: (context, kelvin, child) {
                                return Text(
                                  '$kelvin°',
                                  style: TextStyle(
                                      fontFamily: 'Louis',
                                      color: white,
                                      fontWeight: FontWeight.bold),
                                );
                              },
                            ),
                            Text(
                              'Kelvin',
                              style: TextStyle(
                                fontFamily: 'Louis',
                                color: white,
                              ),
                            ),
                            const SizedBox(
                              height: 15,
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                color: grey,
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
                crossAxisAlignment:
                    CrossAxisAlignment.start, // Mengatur posisi ke kiri
                children: [
                  Row(
                    children: [
                      Text(
                        'Humidity',
                        style: TextStyle(
                          fontFamily: 'Louis',
                          fontSize: 25,
                          color: white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'The following Humidity values are data taken from the DHT22 sensor around your residential area.',
                      style: TextStyle(
                        fontFamily: 'Louis',
                        color: white,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: white,
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            Text(
                              'Current Humidity:',
                              style: TextStyle(
                                color: navy,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                fontFamily: 'Louis',
                              ),
                            ),
                            const SizedBox(height: 5),
                            ValueListenableBuilder<Map<String, dynamic>>(
                              valueListenable: statusKelembabanNotifier,
                              builder: (context, statusKelembaban, child) {
                                final color =
                                    statusKelembaban['color'] ?? Colors.black;
                                return Text(
                                  '${nilaiKelembabanNotifier.value}',
                                  style: TextStyle(
                                    fontFamily: 'Louis',
                                    color: color,
                                    fontSize: 70, // Proporsional
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Persen (%)',
                              style: TextStyle(
                                color: navy,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                fontFamily: 'Louis',
                              ),
                            ),
                            ValueListenableBuilder<Map<String, dynamic>>(
                              valueListenable: statusKelembabanNotifier,
                              builder: (context, statusKelembaban, child) {
                                final status =
                                    statusKelembaban['status'] ?? 'Loading...';
                                return Text(
                                  'Status : $status',
                                  style: TextStyle(
                                    fontFamily: 'Louis',
                                    color: navy,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        ValueListenableBuilder<Map<String, dynamic>>(
                          valueListenable: statusKelembabanNotifier,
                          builder: (context, statusKelembaban, child) {
                            final animationFileHumidity =
                                statusKelembaban['animation'] ??
                                    'lib/assets/loading.json';
                            return Lottie.asset(animationFileHumidity,
                                height: 110);
                          },
                        ),
                      ],
                    ),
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
