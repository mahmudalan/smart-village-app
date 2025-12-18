import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:smart_city/pages/air_quality_page.dart';
import 'package:smart_city/pages/lamp_page.dart';
import 'package:smart_city/pages/dashboard_page.dart';
import 'package:smart_city/pages/sidebar.dart';
import 'AuthPages/landing_page.dart';
import 'community_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int currentIndex = 0;

  void signUserOut(BuildContext context) {
    FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LandingPage()),
    );
  }

  final List<String> pageTitles = [
    "DASHBOARD",
    "AIR QUALITY",
    "STREET LIGHTS",
    "COMMUNITY",
  ];

  @override
  Widget build(BuildContext context) {
    Color navy = const Color(0xff394867);
    Color white = const Color(0xffF1F6F9);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: white,
      appBar: AppBar(
        backgroundColor: white,
        title: Text(
          pageTitles[currentIndex],
          style: TextStyle(
            color: navy,
            fontFamily: 'Louis',
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer(); // Gunakan key untuk membuka drawer
          },
          icon: Image.asset(
            'lib/assets/sidebar.png',
            height: 25,
            color: navy,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              signUserOut(context);
            },
            icon: Image.asset(
              'lib/assets/logout.png',
              height: 25,
              color: navy,
            ),
          ),
        ],
      ),
      drawer: const SideBar(),
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: getSelectedWidget(currentIndex: currentIndex),
      ),
      bottomNavigationBar: SalomonBottomBar(
        currentIndex: currentIndex,
        margin: const EdgeInsets.all(10),
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        items: [
          SalomonBottomBarItem(
            icon: Image.asset('lib/assets/home.png', height: 20),
            title: const Text(
              "Dashboard",
              style: TextStyle(fontFamily: 'Louis'),
            ),
            selectedColor: navy,
          ),
          SalomonBottomBarItem(
            icon: Image.asset('lib/assets/cloud.png', height: 20),
            title: const Text(
              "Air Quality",
              style: TextStyle(fontFamily: 'Louis'),
            ),
            selectedColor: navy,
          ),
          SalomonBottomBarItem(
            icon: Image.asset('lib/assets/light.png', height: 20),
            title: const Text(
              "Lamps",
              style: TextStyle(fontFamily: 'Louis'),
            ),
            selectedColor: navy,
          ),
          SalomonBottomBarItem(
            icon: Image.asset('lib/assets/people.png', height: 20),
            title: const Text(
              "Community",
              style: TextStyle(fontFamily: 'Louis'),
            ),
            selectedColor: navy,
          ),
        ],
      ),
    );
  }

  Widget getSelectedWidget({required int currentIndex}) {
    Widget widget;
    switch (currentIndex) {
      case 0:
        widget = const TempHumidPage();
        break;
      case 1:
        widget = const AirQualityPage();
        break;
      case 2:
        widget = const LampPage();
        break;
      case 3:
        widget = const CommunityPage();
        break;
      default:
        widget = const TempHumidPage();
        break;
    }
    return widget;
  }
}