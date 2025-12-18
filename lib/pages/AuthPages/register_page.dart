import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/google_auth.dart';
import '../../widget/image_appbar.dart';
import '../home_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // text editing controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureconfirmPassword = true;

  void signUserUp() async {
    try {
      // Periksa apakah password dan konfirmasi password cocok
      if (passwordController.text == confirmPasswordController.text) {
        // Buat akun dengan Firebase Auth
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );

        // Navigate to HomePage setelah berhasil mendaftar
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(backgroundColor: Color(0xff394867),content: Text('Welcome to Smart Village, Buddy!', style: TextStyle(color: Color(0xffF1F6F9), fontFamily: 'Louis', fontWeight: FontWeight.bold),)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(backgroundColor: Color(0xff394867),content: Text("Password don't match!", style: TextStyle(color: Color(0xffF1F6F9), fontFamily: 'Louis', fontWeight: FontWeight.bold),)),
        );
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: const Color(0xff394867),content: Text(e.code, style: const TextStyle(color: Color(0xffF1F6F9), fontFamily: 'Louis', fontWeight: FontWeight.bold),)),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);
    return Scaffold(
      backgroundColor: white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            ClipPath(
              clipper: RoundedBottomClipper(),
              child: Container(
                height: 300,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('lib/assets/wpp2.jpeg'), // Replace with your image URL or asset path
                    fit: BoxFit.cover,
                  ),
                ),
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 50,),
                      Text(
                        'Hi, Buddy!',
                        style: TextStyle(
                            fontSize: 50,
                            fontWeight: FontWeight.bold,
                            color: navy,
                            fontFamily: 'Louis'
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You don\'t have an account yet, right?\nLet\'s create an account for you!',
                        style: TextStyle(
                            fontSize: 16,
                            color: darkNavy,
                            fontFamily: 'Louis'
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20,),
            Container(
              decoration: BoxDecoration(
                color: white,
                border: Border.all(color: navy),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                style: TextStyle(color: darkNavy, fontFamily: 'Louis'),
                controller: emailController,
                cursorColor: navy,
                obscureText: false,
                decoration: InputDecoration(
                  icon: Image.asset('lib/assets/arroba.png', height: 20, color: darkNavy,),
                  border: InputBorder.none,
                  hintText: 'Email',
                  hintStyle: TextStyle(color: darkNavy, fontFamily: 'Louis'),
                ),
              ),
            ),
            const SizedBox(height: 10,),
            Container(
              decoration: BoxDecoration(
                color: white,
                border: Border.all(color: navy),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                style: TextStyle(color: darkNavy, fontFamily: 'Louis'),
                controller: passwordController,
                obscureText: _obscurePassword,
                cursorColor: navy,
                decoration: InputDecoration(
                  icon: Image.asset('lib/assets/lock.png', height: 20, color: darkNavy,),
                  border: InputBorder.none,
                  hintText: 'Password',
                  hintStyle: TextStyle(color: darkNavy, fontFamily: 'Louis'),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: grey,
                      size: 25,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),

            const SizedBox(height: 10,),
            Container(
              decoration: BoxDecoration(
                color: white,
                border: Border.all(color: navy),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                style: TextStyle(color: darkNavy, fontFamily: 'Louis'),
                controller: confirmPasswordController,
                cursorColor: navy,
                obscureText: _obscureconfirmPassword,
                decoration: InputDecoration(
                  icon: Image.asset('lib/assets/lock.png', height: 20, color: darkNavy,),
                  border: InputBorder.none,
                  hintText: 'Confirm Password',
                  hintStyle: TextStyle(color: darkNavy, fontFamily: 'Louis'),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureconfirmPassword ? Icons.visibility_off : Icons.visibility,
                      color: grey,
                      size: 25,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureconfirmPassword = !_obscureconfirmPassword;
                      });
                    },
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            const SizedBox(height: 20,),
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navy,

                    minimumSize: const Size(100, 50),
                  ),
                  onPressed: signUserUp,
                  child: Center(
                      child: Text('Sign In',
                          style: TextStyle(
                              color: white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: 'Louis'
                          )
                      )
                  )
              ),
            ),
            // or continue with
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Row(
                children: [
                  Expanded(
                    child: Divider(
                      thickness: 0.5,
                      color: darkNavy,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Text(
                      'Or continue register with',
                      style: TextStyle(color: darkNavy, fontFamily: 'Louis'),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      thickness: 0.5,
                      color: darkNavy,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkNavy,
                    minimumSize: const Size(100, 50),
                  ),
                  onPressed: () async {
                    try {
                      // Lakukan sign in dengan Google
                      await AuthGoogle().signInWithGoogle();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const HomePage()),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(backgroundColor: navy,content: Text('Welcome to Smart Village, Buddy!', style: TextStyle(color: white, fontFamily: 'Louis', fontWeight: FontWeight.bold),)),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(backgroundColor: navy,content: Text('Failed to sign in with Google!', style: TextStyle(color: white, fontFamily: 'Louis', fontWeight: FontWeight.bold),)),
                      );
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('lib/assets/google.png', height: 20,),
                      const SizedBox(width: 10,),
                      const Text('Sign up with Google',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: 'Louis'
                          )
                      ),
                    ],
                  )
              ),
            ),
          ],
        ),
      ),
    );
  }
}

