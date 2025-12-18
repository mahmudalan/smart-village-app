import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:smart_city/pages/AuthPages/auth_screen.dart';
import 'package:smart_city/services/firebase_options.dart';
import 'package:smart_city/services/notif_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  //local notifications
  NotifService().initNotification();

  //connection to Supabase
  await Supabase.initialize(
    url: 'https://fsznocgcbqaxvbwxgiba.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZzem5vY2djYnFheHZid3hnaWJhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3MzI1NTY4MzYsImV4cCI6MjA0ODEzMjgzNn0.DQ34cIJqKSuMXTbC4xiuYtUnMbjpEl8v7_ld9M1pmGU',
  );

  //connection to Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff394867)),
        useMaterial3: true,
      ),
      home: const AuthScreen(),
    );
  }
}
