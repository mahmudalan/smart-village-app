import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smart_city/pages/home_page.dart';
import 'landing_page.dart';


class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {

  Future<void> requestLocationPermission() async {

    var location = await Permission.location.request();
    if (location.isGranted) {
      if (kDebugMode) {
        print("Izin lokasi diberikan");
      }
    } else if (location.isDenied) {
      if (kDebugMode) {
        print("Izin lokasi ditolak");
      }
      openAppSettings();
    } else if (location.isPermanentlyDenied) {
      if (kDebugMode) {
        print("Izin lokasi ditolak secara permanen. Membuka pengaturan...");
      }
      openAppSettings();
    }
  }

  @override
  void initState(){
    super.initState();
    requestLocationPermission();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.hasData){
              return const HomePage();
            }
            else {
              return const LandingPage();
            }
          }
      ),
    );
  }
}

