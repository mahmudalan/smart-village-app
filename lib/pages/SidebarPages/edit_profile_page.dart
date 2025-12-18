import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  File? _imageFile;

  Future<void> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });
    }
  }

  Future<String?> uploadImage() async {
    if (_imageFile == null) return null;
    final fileName = DateTime.now().microsecondsSinceEpoch.toString();
    final path = 'uploads/$fileName';

    try {
      await Supabase.instance.client.storage
          .from('photoProfile')
          .upload(path, _imageFile!);

      final publicUrl = Supabase.instance.client.storage
          .from('photoProfile')
          .getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xff394867),
          content: Text("Image upload failed: $e"),
        ),
      );
      return null;
    }
  }

  Future<void> _updateProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await user.email!;
        await user.updateDisplayName(_usernameController.text);

        if (_imageFile != null) {
          final photoURL = await uploadImage();
          if (photoURL != null) {
            await user.updatePhotoURL(photoURL);
          }
        }

        await user.reload();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xff394867),
            content: Text("Profile updated successfully!"),
          ),
        );
        setState(() {});
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xff394867),
            content: Text("Failed to update profile: $e"),
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _emailController.text = user.email ?? '';
      _usernameController.text = user.displayName ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: white,
      floatingActionButton: FloatingActionButton(
        onPressed: _updateProfile,
        backgroundColor: navy,
        child: Image.asset(
          'lib/assets/diskette.png',
          height: 20,
          color: white,
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'EDIT PROFILE',
          style: TextStyle(
            fontFamily: 'Louis',
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        leading: InkWell(
          onTap: () {
            Navigator.of(context).pop();
          },
          borderRadius: BorderRadius.circular(8),
          splashColor: grey.withOpacity(0.3),
          highlightColor: grey.withOpacity(0.1),
          child: Center(
            child: Image.asset(
              'lib/assets/left.png',
              color: navy,
              height: 20,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 80),
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: white, width: 4),),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                    borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
                    image: const DecorationImage(
                      image: AssetImage('lib/assets/wpp2.jpeg'),
                      fit: BoxFit.cover
                    )
                  ),
                ),
                Positioned(
                  top: 210,  // Geser CircleAvatar ke bawah
                  left: MediaQuery.of(context).size.width / 2 - 80, // Posisikan CircleAvatar di tengah
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle, // Bentuk lingkaran
                      border: Border.all(
                        color: white, // Warna border
                        width: 4,    // Ketebalan border
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 80,
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!)
                          : (user?.photoURL != null
                          ? NetworkImage(user!.photoURL!)
                          : const AssetImage('lib/assets/user.png')
                      as ImageProvider),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () => pickImage(ImageSource.camera),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: white,
                        ),
                        child: Image.asset('lib/assets/camera.png', height: 25, color: navy,)
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () => pickImage(ImageSource.gallery),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: white,
                        ),
                        child: Image.asset('lib/assets/image-gallery.png', height: 25, color: navy,)
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Account Details :', style: TextStyle(
                    color: navy,
                    fontFamily: 'Louis',
                    fontWeight: FontWeight.bold,
                    fontSize: 25
                  ),),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'Username :',
                        style: TextStyle(
                          color: navy,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Louis',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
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
                    child: TextField(
                      style: TextStyle(
                        fontFamily: 'Louis',
                        color: grey,
                        fontWeight: FontWeight.bold,
                      ),
                      controller: _usernameController,
                      cursorColor: navy,
                      decoration: InputDecoration(
                        icon: Image.asset(
                          'lib/assets/username.png',
                          height: 20,
                          color: navy,
                        ),
                        hintText: 'Username',
                        hintStyle: TextStyle(color: grey, fontFamily: 'Louis'),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text(
                        'Email :',
                        style: TextStyle(
                          color: navy,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Louis',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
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
                    child: TextField(
                      enabled: false,
                      style: TextStyle(
                        fontFamily: 'Louis',
                        color: grey,
                        fontWeight: FontWeight.bold,
                      ),
                      controller: _emailController,
                      cursorColor: navy,
                      decoration: InputDecoration(
                        icon: Image.asset(
                          'lib/assets/arroba.png',
                          height: 20,
                          color: navy,
                        ),
                        hintText: 'Username',
                        hintStyle: TextStyle(color: grey, fontFamily: 'Louis'),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
