import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';
import '../services/realtime_db.dart';
import '../widget/toggle_button_lamp.dart';

class LampPage extends StatefulWidget {
  const LampPage({super.key});

  @override
  State<LampPage> createState() => _LampPageState();
}

class _LampPageState extends State<LampPage> {
  final ValueNotifier<num> nilaiCahayaNotifier = ValueNotifier(0);
  final ValueNotifier<Map<String, dynamic>> statusCahayaNotifier = ValueNotifier({});
  final ValueNotifier<String> modeLampuStatus = ValueNotifier<String>("AUTO");
  final ValueNotifier<String> lamp1Status = ValueNotifier<String>("OFF");
  final ValueNotifier<String> lamp2Status = ValueNotifier<String>("OFF");
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier(true);

  lampControl() {
    // Sinkronisasi nilai awal dari Firebase
    modeLampu.onValue.listen((event){
      modeLampuStatus.value = event.snapshot.value as String? ?? "AUTO";
    });

    lamp1.onValue.listen((event) {
      lamp1Status.value = event.snapshot.value as String? ?? "OFF";
    });

    lamp2.onValue.listen((event) {
      lamp2Status.value = event.snapshot.value as String? ?? "OFF";
    });
  }

  Future<void> toggleLamp(DatabaseReference lampRef, ValueNotifier<String> notifier) async {
    final newValue = notifier.value == "ON" ? "OFF" : "ON";
    notifier.value = newValue; // Perbarui UI segera
    await lampRef.set(newValue); // Kirim ke Firebase
  }

  Future<void> toggleModeLamp(DatabaseReference modeRef, ValueNotifier<String> notifier) async {
    final newValue = notifier.value == "MAN" ? "AUTO" : "MAN";
    notifier.value = newValue;
    await modeRef.set(newValue);
  }

  @override
  void initState() {
    super.initState();
    dataCahaya.onValue.listen((event) {
      final getdataCahaya = event.snapshot;
      final nilaiCahaya = ((getdataCahaya.value ?? 0) as num).ceil();

      // Update nilai cahaya
      nilaiCahayaNotifier.value = nilaiCahaya;
      isLoadingNotifier.value = false; // Hentikan loading state

      List<Color> warnaLatar = [];
      String kondisiCahaya;
      String statusLampu;
      String gambarLampu;
      if (nilaiCahaya > 5) {
        kondisiCahaya = 'BRIGHT';
        statusLampu = 'OFF';
        gambarLampu = 'lib/assets/lamp.png';
        warnaLatar = [
          const Color(0xff9BA4B5),
          const Color(0xff9BA4B5),
          const Color(0xff394867),
          const Color(0xff273145),

        ];
      } else {
        kondisiCahaya = 'DARK';
        statusLampu = 'ON';
        gambarLampu = 'lib/assets/lamp2.png';
        warnaLatar = [
          const Color(0xfff5f39d),
          const Color(0xff9BA4B5),
          const Color(0xff394867),
          const Color(0xff212A3E)
        ];
      }

      // Update status cahaya
      statusCahayaNotifier.value = {'kondisi': kondisiCahaya, 'status': statusLampu, 'lampu' : gambarLampu, 'warna' : warnaLatar};
    });
  }

  // Stream untuk waktu real-time
  Stream<DateTime> _timeStream() async* {
    while (true) {
      yield DateTime.now();
      await Future.delayed(const Duration(seconds: 1));
    }
  }

  @override
  void dispose() {
    // Pastikan untuk menghapus listener
    nilaiCahayaNotifier.dispose();
    statusCahayaNotifier.dispose();
    isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Warna tema
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);

    return ValueListenableBuilder<bool>(
      valueListenable: isLoadingNotifier,
      builder: (context, isLoading, child) {
          if (isLoading) {
            return Scaffold(
              backgroundColor: white,
              body: Center(
                child: Lottie.asset('lib/assets/loading.json', height: 110),
              ),
            );
          }
        return SingleChildScrollView(
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  child: ValueListenableBuilder<Map<String, dynamic>>(
                    valueListenable: statusCahayaNotifier,
                      builder: (context, statusCahaya, child) {
                      final warnaLampu = statusCahaya['warna'] as List<Color>;
                      return Container(
                        decoration: BoxDecoration(
                          color: grey,
                          gradient: LinearGradient(
                            colors: warnaLampu,
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter
                          ),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        height: MediaQuery.of(context).size.height * 0.5,
                        child: Stack(
                          children: [
                            // Background Image
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: ValueListenableBuilder<Map<String, dynamic>>(
                                valueListenable: statusCahayaNotifier,
                                builder: (context, statusCahaya, child) {
                                  final gambarLampu = statusCahaya['lampu'];
                                  return Image.asset(
                                    gambarLampu,
                                    fit: BoxFit.cover,
                                    width: 300,
                                    height: 390,
                                  );
                                }
                              )
                            ),
                            Positioned(
                              top: 20,
                              right: 15,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  StreamBuilder(
                                    stream: _timeStream(),
                                    builder: (context, snapshot){
                                      if (!snapshot.hasData) return const SizedBox.shrink();
                                      DateTime now = snapshot.data!;
                                      String time = DateFormat('HH:mm').format(now);
                                      String day = DateFormat('EEEE').format(now).toUpperCase();
                                      String date = DateFormat('d MMMM yyyy').format(now);
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            time,
                                            style: TextStyle(
                                              fontSize: 40,
                                              fontFamily: 'Louis',
                                              fontWeight: FontWeight.bold,
                                              color: white,
                                            ),
                                          ),
                                          Text(
                                            day,
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontFamily: 'Louis',
                                              fontWeight: FontWeight.bold,
                                              color: white,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            date,
                                            style: TextStyle(
                                              color: white,
                                              fontFamily: 'Louis',
                                            ),
                                          ),

                                        ],
                                      );
                                    }
                                  ),
                                  const SizedBox(height: 20,),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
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
                                            Text(
                                              'Light Intensity',
                                              style: TextStyle(
                                                color: navy,
                                                fontFamily: 'Louis',
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            ValueListenableBuilder<num>(
                                              valueListenable: nilaiCahayaNotifier,
                                              builder: (context, nilaiCahaya, _) {
                                                return SleekCircularSlider(
                                                  appearance: CircularSliderAppearance(
                                                    customWidths: CustomSliderWidths(
                                                      progressBarWidth: 8,
                                                      trackWidth: 4,
                                                      handlerSize: 3,
                                                      shadowWidth: 17
                                                    ),
                                                    animationEnabled: true,
                                                    size: 90,
                                                    startAngle: 150,
                                                    angleRange: 240,
                                                    customColors: CustomSliderColors(
                                                      progressBarColor: white,
                                                      dotColor: navy,
                                                      trackColor: grey,
                                                      shadowColor: navy,
                                                    ),
                                                    infoProperties: InfoProperties(
                                                      modifier: (double value) {
                                                        return ''; // Tidak menampilkan angka
                                                      },
                                                    ),
                                                  ),
                                                  max: 100,
                                                  min: 0,
                                                  initialValue: nilaiCahaya.toDouble(),
                                                  onChange: null,
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10), // Spacer antara container
                                      // Container: Light Value
                                      Container(
                                        height: 137,
                                        width: 90,
                                        padding: const EdgeInsets.all(10),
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
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Light Value',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: navy,
                                                fontFamily: 'Louis',
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            ValueListenableBuilder<Map<String, dynamic>>(
                                              valueListenable: statusCahayaNotifier,
                                              builder: (context, statusCahaya, child) {
                                                return Text(
                                                  '${nilaiCahayaNotifier.value}',
                                                  style: TextStyle(
                                                    fontFamily: 'Louis',
                                                    color: darkNavy,
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                );
                                              },
                                            ),
                                            Text(
                                              textAlign: TextAlign.center,
                                              'Intensity (Lux)',
                                              style: TextStyle(
                                                color: grey,
                                                fontFamily: 'Louis',
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      Container(
                                        width: 110,
                                        height: 90,
                                        padding: const EdgeInsets.all(10),
                                        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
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
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Light\nStatus',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: navy,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: 'Louis',
                                              ),
                                            ),
                                            ValueListenableBuilder<Map<String, dynamic>>(
                                              valueListenable: statusCahayaNotifier,
                                              builder: (context, statusCahaya, child) {
                                                final kondisiCahaya = statusCahaya['kondisi'];
                                                return Text(
                                                  textAlign: TextAlign.justify,
                                                  kondisiCahaya,
                                                  style: TextStyle(
                                                      fontFamily: 'Louis',
                                                      color: grey,
                                                    fontWeight: FontWeight.bold
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        width: 90,
                                        height: 90,
                                        padding: const EdgeInsets.all(10),
                                        margin: const EdgeInsets.symmetric(vertical: 10),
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
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Lamps\nStatus',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: navy,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: 'Louis',
                                              ),
                                            ),
                                            ValueListenableBuilder<Map<String, dynamic>>(
                                              valueListenable: statusCahayaNotifier,
                                              builder: (context, statusCahaya, child) {
                                                final statusLampu = statusCahaya['status'];
                                                return Text(
                                                  textAlign: TextAlign.justify,
                                                  statusLampu,
                                                  style: TextStyle(
                                                      fontFamily: 'Louis',
                                                      color: grey,
                                                      fontWeight: FontWeight.bold
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 15),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      )
                    ]  
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Street Lights',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: navy,
                              fontFamily: 'Louis'
                            ),
                          ),
                          ValueListenableBuilder<String>(
                            valueListenable: modeLampuStatus,
                            builder: (context, value, child) {
                              return Transform.scale(
                                scale: 0.8,
                                child: Switch(
                                  inactiveThumbColor: Colors.grey,
                                  inactiveTrackColor: Colors.grey.withOpacity(0.3),
                                  activeColor: darkNavy,
                                  activeTrackColor: navy,
                                  value: value == "MAN",
                                  onChanged: (_) => toggleModeLamp(modeLampu, modeLampuStatus),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      ValueListenableBuilder<String>(
                        valueListenable: modeLampuStatus,
                        builder: (context, value, child) {
                          return Text(
                            value == "MAN" ? 'MANUAL MODE' : 'AUTOMATIC MODE',
                            style: TextStyle(
                              color: navy,
                              fontFamily: 'Louis',
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10,),
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: grey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              'lib/assets/pin.png',
                              height: 20,
                              color: white,
                            ),
                            Text(
                              ' Jl. KH. Marzuki Yahya, Sukmajaya, Kota Depok.',
                              style: TextStyle(
                                fontFamily: 'Louis',
                                color: white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          LampWidget(
                            title: "Lamp 1",
                            color: Colors.green,
                            notifier: lamp1Status,
                            onToggle: () => toggleLamp(lamp1, lamp1Status),
                          ),
                          const SizedBox(width: 10,),
                          LampWidget(
                            title: "Lamp 2",
                            color: Colors.blue,
                            notifier: lamp2Status,
                            onToggle: () => toggleLamp(lamp2, lamp2Status),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10,)
              ],
            ),
          ),
        );
      },
    );
  }
}
