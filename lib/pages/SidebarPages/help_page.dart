import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:smart_city/pages/SidebarPages/detail_sensor_page.dart';
import 'package:smart_city/widget/sensor_model.dart';

import '../../widget/sensor_data.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _sections = [
    {
      'title': 'Page Dashboard',
      'description':
      'Fungsi: Memantau kondisi cuaca, temperatur, dan kelembaban di sekitar perumahan/village.\nDeskripsi: Halaman ini menampilkan keterangan keadaan cuaca, suhu, dan kelembaban di sekitar perumahan/village secara realtime.',
    },
    {
      'title': 'Page Air Quality',
      'description':
      'Fungsi: Memantau kualitas udara di sekitar perumahan/village.\nDeskripsi: Halaman ini menampilkan nilai kualitas udara berdasarkan ppm (parts per million) partikel udara berbahaya yang di-input sensor.',
    },
    {
      'title': 'Page Streets Light',
      'description':
      'Fungsi: Memantau nilai intensitas cahaya matahari dan pengontrolan lampu jalan.\nDeskripsi: Halaman ini menampilkan nilai intensitas cahaya (lux) untuk mengontrol lampu jalan secara otomatis. Lampu jalan juga dapat dikendalikan secara manual melalui switch button pada halaman Street Light.',
    },
    {
      'title': 'Page Community',
      'description':
      'Fungsi: Media komunikasi sosial penduduk perumahan/village untuk berbagi kabar atau informasi penting.\nDeskripsi: Halaman ini menampilkan berita dan informasi yang dibagikan pengguna lainnya. Pengguna bebas mengunggah informasi/berita untuk dibagikan.',
    },
    {
      'title': 'Page Street Camera',
      'description':
      'Fungsi: Memantau kondisi lingkungan perumahan.\nDeskripsi: Halaman ini berfungsi untuk menampilkan gambar hasil foto dari kamera pengawas di sekitar lingkungan perumahan sehingga pengguna dapat merasa aman karena lingkungan perumahan terpantau kamera',
    },
    {
      'title': 'Page Edit Profile',
      'description':
      'Fungsi: Mengubah username dan foto profil pengguna.\nDeskripsi: Halaman ini berfungsi untuk mengubah username dan foto profil pengguna. Pengguna dapat mengunggah gambar dari gallery device masing-masing.',
    },
    {
      'title': 'Page Contact Us',
      'description':
      'Fungsi: Media komunikasi antara pengguna dengan pengembang.\nDeskripsi: Halaman ini memberikan kesempatan bagi pengguna untuk memberikan saran, pendapat, dan kritik kepada pengembang.',
    },
    {
      'title': 'Page Help',
      'description':
      'Fungsi: Panduan dan manual book penggunaan aplikasi dan sistem pintar Smart Village.\nDeskripsi: Halaman ini memberikan panduan penjelasan fitur pada aplikasi, penggunaan aplikasi, dan perawatan alat sistem pintar Smart Village.',
    },
  ];

  void _scrollToSection(String sectionTitle) {
    int index = _sections.indexWhere((section) => section['title'] == sectionTitle);
    if (index != -1) {
      _scrollController.animateTo(
        index * 150.0, // Adjust scroll offset based on your layout
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  List<String> _getTitles() {
    return _sections.map((section) => section['title']!).toList();
  }


  @override
  Widget build(BuildContext context) {
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);

    return Scaffold(
      backgroundColor: white,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'HELP AND GUIDES',
          style: TextStyle(
            fontFamily: 'Louis',
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        backgroundColor: white,
        leading: InkWell(
          onTap: () {
            Navigator.of(context).pop();
          },
          borderRadius: BorderRadius.circular(8),
          splashColor: grey.withOpacity(0.3), // Warna efek ripple
          highlightColor: grey.withOpacity(0.1), // Warna saat ditekan
          child: Center(
            child: Image.asset(
              'lib/assets/left.png',
              color: navy,
              height: 20,
            ),
          ),

        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TypeAheadField<String>(
              suggestionsCallback: (pattern) {
                return _getTitles()
                    .where((title) =>
                    title.toLowerCase().contains(pattern.toLowerCase()))
                    .toList();
              },
              itemBuilder: (context, suggestion) {
                return ListTile(
                  tileColor: white, // Latar belakang putih
                  title: Text(
                    suggestion,
                    style: TextStyle(
                      color: navy,
                      fontFamily: 'Louis',
                    ),
                  ),
                );
              },
              onSuggestionSelected: (suggestion) {
                _scrollToSection(suggestion);
              },
              noItemsFoundBuilder: (context) {
                return Container(
                  color: white,
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Text(
                        'No Items Found',
                        textAlign: TextAlign.center, // Menengah teks
                        style: TextStyle(
                          color: grey,
                          fontFamily: 'Louis',
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                );
              },
              textFieldConfiguration: TextFieldConfiguration(
                cursorColor: navy,
                style: TextStyle(
                  fontFamily: 'Louis',
                  color: navy,
                ),
                decoration: InputDecoration(
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: navy, width: 2),
                  ),
                  hintText: 'Search for questions or guides...',
                  hintStyle: TextStyle(
                    fontFamily: 'Louis',
                    color: navy,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: navy,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: sensor.length,
                itemBuilder: (_, index) {
                  SensorModel sensordata = sensor[index];
                  return Container(
                    width: 220,
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: GestureDetector(
                      onTap: (){
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => DetailSensorPage(sensordata: sensordata)),
                        );
                      },
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.asset(
                                sensordata.imagePath,
                                fit: BoxFit.cover,
                                height: 80,
                                width: 80,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sensordata.nameSensor,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: navy,
                                    fontFamily: 'Louis',
                                  ),
                                ),
                                Text(
                                  sensordata.descSensor,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                  style: TextStyle(
                                    color: navy,
                                    fontFamily: 'Louis',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _sections.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                  child: Container(
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: grey),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _sections[index]['title']!,
                            style: TextStyle(
                              color: navy,
                              fontFamily: 'Louis',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _sections[index]['description']!,
                            textAlign: TextAlign.justify,
                            style: TextStyle(
                              color: darkNavy,
                              fontFamily: 'Louis',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
