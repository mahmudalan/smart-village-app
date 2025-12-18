import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_city/pages/AuthPages/register_page.dart';
import '../../services/google_auth.dart';
import '../../widget/image_appbar.dart';
import '../home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  // text editing controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _obscurePassword = true;

    void signUserIn() async {
      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text,
          password: passwordController.text,
        );
        // Navigate to HomePage after successful login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(backgroundColor: Color(0xff394867),content: Text('Welcome to Smart Village, Buddy!', style: TextStyle(color: Color(0xffF1F6F9), fontFamily: 'Louis', fontWeight: FontWeight.bold),)),
        );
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
                        'HELLO!',
                        style: TextStyle(
                          fontSize: 50,
                          fontWeight: FontWeight.bold,
                          color: navy,
                          fontFamily: 'Louis'
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Welcome Back, Buddy!\nLogin to Your Account',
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
                cursorColor: navy,
                controller: emailController,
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
            // forgot password?
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Forgot Password?',
                    style: TextStyle(color: darkNavy, fontFamily: 'Louis'),
                  ),
                ],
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
                  onPressed: signUserIn,
                  child: Center(
                      child: Text('Log In',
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
                      'Or continue with',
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
                        const SnackBar(backgroundColor: Color(0xff394867),content: Text('Welcome to Smart Village, Buddy!', style: TextStyle(color: Color(0xffF1F6F9), fontFamily: 'Louis', fontWeight: FontWeight.bold),)),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(backgroundColor: Color(0xff394867),content: Text('Failed to sign in with Google!', style: TextStyle(color: Color(0xffF1F6F9), fontFamily: 'Louis', fontWeight: FontWeight.bold),)),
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
            const SizedBox(height: 70),

            // not a member? register now
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Don't have an account?",
                  style: TextStyle(color: darkNavy, fontFamily: 'Louis'),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: (){
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterPage()),
                    );
                  },
                  child: const Text(
                    'Register Now',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Louis'
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
