import 'package:flutter/material.dart';

class FullScreenImage extends StatelessWidget {
  final String imageUrl;

  const FullScreenImage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: InteractiveViewer(
          panEnabled: true, // Memungkinkan pengguna menggeser gambar
          boundaryMargin: const EdgeInsets.all(0), // Memberikan ruang di sekitar gambar
          minScale: 1, // Zoom out minimum
          maxScale: 3.0, // Zoom in maksimum
          child: Center(
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain, // Memastikan gambar menyesuaikan layar
            ),
          ),
        ),
      ),
    );
  }
}