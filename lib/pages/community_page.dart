import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widget/list_post.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final TextEditingController postController = TextEditingController();
  final List<File> _imageFiles = [];
  bool _isUploading = false;


  Future<void> pickImages() async {
    final ImagePicker picker = ImagePicker();

    // Menampilkan dialog untuk memilih antara kamera atau galeri
    final pickedSource = await showDialog<ImageSource>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xffF1F6F9),
          shadowColor: Colors.black26,
          title: const Text('Select image source', style: TextStyle(
            color: Color(0xff394867),
            fontWeight: FontWeight.bold,
            fontFamily: 'Louis'
          ),),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, ImageSource.camera);
              },
              child: const Text('Camera', style: TextStyle(
                  color: Color(0xff394867),
                  fontFamily: 'Louis'
              ),)
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, ImageSource.gallery);
              },
              child: const Text('Gallery', style: TextStyle(
                  color: Color(0xff394867),
                  fontFamily: 'Louis'
              ),)
            ),
          ],
        );
      },
    );

    if (pickedSource != null) {
      // Menentukan apakah sumber gambar adalah kamera atau galeri
      final XFile? image = await picker.pickImage(source: pickedSource);

      if (image != null) {
        setState(() {
          _imageFiles.add(File(image.path));
        });
      }
    }
  }


  Future<List<String>> uploadImages(List<File> imageFiles) async {
    List<String> imageUrls = [];
    for (var imageFile in imageFiles) {
      final fileName = DateTime.now().microsecondsSinceEpoch.toString();
      final path = 'UploadedPost/$fileName';

      try {
        await Supabase.instance.client.storage
            .from('post')
            .upload(path, imageFile);

        final publicUrl = Supabase.instance.client.storage
            .from('post')
            .getPublicUrl(path);
        imageUrls.add(publicUrl);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xff394867),
            content: Text("Image upload failed: $e"),
          ),
        );
      }
    }
    return imageUrls;
  }

  void postContent() async {
    if (postController.text.isNotEmpty || _imageFiles.isNotEmpty) {
      setState(() {
        _isUploading = true;
      });
      try {
        List<String> imageUrls = [];
        if (_imageFiles.isNotEmpty) {
          imageUrls = await uploadImages(_imageFiles);
        }
        await _audioPlayer.play(AssetSource('sounds/post.mp3')).catchError((error) {
          if (kDebugMode) {
            print('Error memutar suara: $error');
          }
        });
        await FirebaseFirestore.instance.collection('posts').add({
          'userId': FirebaseAuth.instance.currentUser?.uid,
          'userName': FirebaseAuth.instance.currentUser?.displayName ?? 'Anonim',
          'userPhoto': FirebaseAuth.instance.currentUser?.photoURL ?? '',
          'content': postController.text.trim(),
          'imageUrls': imageUrls,
          'timestamp': FieldValue.serverTimestamp(),
          'likesCount': 0,
        });

        postController.clear();
        _imageFiles.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xff394867),
            content: Text('Post successfully uploaded!'),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xff394867),
            content: Text('There is an error: $e'),
          ),
        );
      } finally {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);
    return SafeArea(
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: white,
              border: Border.all(color: grey),
              borderRadius: BorderRadius.circular(20),
            ),
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        cursorColor: navy,
                        style: TextStyle(
                          fontFamily: 'Louis',
                          color: navy
                        ),
                        controller: postController,
                        decoration: InputDecoration(
                          focusColor: navy,
                          icon: IconButton(
                            icon: Image.asset(
                              'lib/assets/image.png',
                              height: 25,
                              color: grey,
                            ),
                            onPressed: pickImages,
                          ),
                          hintText: 'What do you want to share?',
                          hintStyle: TextStyle(
                            color: grey,
                            fontFamily: 'Louis'
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Image.asset(
                        'lib/assets/send.png',
                        height: 20,
                        color: navy,
                      ),
                      onPressed: _isUploading ? null : postContent,
                    ),
                  ],
                ),
                if (_imageFiles.isNotEmpty)
                  SizedBox(
                    height: 150,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _imageFiles.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Stack(
                            children: [
                              Image.file(
                                _imageFiles[index],
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _imageFiles.removeAt(index);
                                    });
                                  },
                                  child: Icon(
                                    Icons.cancel,
                                    color: darkNavy,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          const Expanded(child: PostList()),
        ],
      ),
    );
  }
}