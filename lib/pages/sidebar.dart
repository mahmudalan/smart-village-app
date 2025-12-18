import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_city/pages/AuthPages/auth_screen.dart';
import 'package:smart_city/pages/SidebarPages/contact_page.dart';
import 'package:smart_city/pages/SidebarPages/edit_profile_page.dart';
import 'package:smart_city/pages/SidebarPages/camera_page.dart';
import 'package:smart_city/pages/SidebarPages/statistics_page.dart';
import 'package:smart_city/widget/sidebarComponent.dart';
import 'AuthPages/landing_page.dart';
import 'SidebarPages/help_page.dart';

class SideBar extends StatelessWidget {
  const SideBar({super.key});

  void signUserOut(BuildContext context) {
    FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LandingPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    String version = "1.0.5";
    final currentUser = FirebaseAuth.instance.currentUser;

    // Default values
    String displayName = currentUser?.displayName ?? "Anonim";
    String email = currentUser?.email ?? "Email Not Found";

    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);

    return Drawer(
      backgroundColor: darkNavy,
      shadowColor: navy,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: navy,
            ),
            padding: const EdgeInsets.fromLTRB(20, 30, 20, 20), // Padding kiri, atas, kanan, bawah
            width: double.infinity, // Pastikan lebar sesuai dengan sidebar
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: navy,
                  child: ClipOval(
                    child: currentUser?.photoURL != null
                        ? Image.network(
                      currentUser!.photoURL!,
                      fit: BoxFit.cover,
                      width: 100,
                      height: 100,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) {
                          return child;
                        }
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                (loadingProgress.expectedTotalBytes ?? 1)
                                : null,
                            color: navy,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          'lib/assets/user.png',
                          fit: BoxFit.cover,
                          width: 100,
                          height: 100,
                        );
                      },
                    )
                        : Image.asset(
                      'lib/assets/user.png',
                      fit: BoxFit.cover,
                      width: 100,
                      height: 100,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Louis',
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  email,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'Louis',
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          // Daftar menu dibuat dalam Expanded agar kontennya bisa mendorong bagian bawah
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SidebarComponent(
                  imagePath: 'lib/assets/dashboard.png',
                  title: "D A S H B O A R D",
                  pageRoute: () => const AuthScreen(),
                ),
                SidebarComponent(
                  imagePath: 'lib/assets/line-chart.png',
                  title: 'S T A T I S T I C S',
                  pageRoute: () => const StatisticsPage(),
                ),
                SidebarComponent(
                  imagePath: 'lib/assets/camera.png',
                  title: "S T R E E T  C A M E R A",
                  pageRoute: () => const CameraPage(),
                ),
                SidebarComponent(
                  imagePath: 'lib/assets/profile.png',
                  title: "E D I T   P R O F I L E",
                  pageRoute: () => const ProfilePage(),
                ),
                SidebarComponent(
                  imagePath: 'lib/assets/telephone.png',
                  title: "C O N T A C T  U S",
                  pageRoute: () => const ContactPage(),
                ),
                SidebarComponent(
                  imagePath: 'lib/assets/question.png',
                  title: 'H E L P',
                  pageRoute: () => const HelpPage(),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 15),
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
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: navy,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'lib/assets/logout.png',
                        height: 20,
                        color: white,
                      ),
                    ),
                    title: Text(
                      'S I G N   O U T',
                      style: TextStyle(
                        fontFamily: 'Louis',
                        color: navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    onTap: () {
                      signUserOut(context);
                    },
                  ),
                ),
              ],
            ),
          ),
          // Bagian teks Smart Village dipisahkan agar tetap di bawah
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Center(
              child: Text(
                'Smart Village | $version',
                style: TextStyle(
                  fontFamily: 'Louis',
                  fontWeight: FontWeight.bold,
                  color: grey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
