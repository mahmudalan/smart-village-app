import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:http/http.dart' as http;

enum DateFilterType {
  all,
  today,
  yesterday,
  last7Days,
  last30Days,
  customRange,
  specificDate
}

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  List<Map<String, dynamic>> images = [];
  bool isLoading = true;
  DateFilterType currentFilter = DateFilterType.all;
  DateTime? filterDate;
  DateTimeRange? dateRange;
  final TextEditingController dateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchImages();
  }

  Future<void> fetchImages() async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await supabase.storage.from('camera').list();
      if (response.isNotEmpty) {
        List<Map<String, dynamic>> imageList = [];

        for (var file in response) {
          // Skip the placeholder file
          if (file.name == '.emptyFolderPlaceholder') continue;

          final url = supabase.storage.from('camera').getPublicUrl(file.name);
          final createdAtString = file.metadata?['lastModified'];
          DateTime createdAt = DateTime.now();

          if (createdAtString != null) {
            try {
              createdAt = DateTime.parse(createdAtString).toUtc().add(const Duration(hours: 7));
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: const Color(0xff394867),
                  content: Text("Error: $e"),
                ),
              );
            }
          }

          imageList.add({
            'url': url,
            'size': (file.metadata?['size'] ?? 0) / 1024, // Ukuran dalam KB
            'date': createdAt,
          });
        }

        setState(() {
          images = imageList;
          isLoading = false;
        });
      } else {
        setState(() {
          images = [];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xff394867),
          content: Text("Error fetching images: $e"),
        ),
      );
    }
  }

  void filterImagesByDate(DateFilterType filterType, {DateTime? specificDate, DateTimeRange? range}) {
    setState(() {
      currentFilter = filterType;
      filterDate = specificDate;
      dateRange = range;

      switch (filterType) {
        case DateFilterType.all:
          dateController.text = 'All Images';
          break;
        case DateFilterType.today:
          dateController.text = 'Today';
          break;
        case DateFilterType.yesterday:
          dateController.text = 'Yesterday';
          break;
        case DateFilterType.last7Days:
          dateController.text = 'Last 7 Days';
          break;
        case DateFilterType.last30Days:
          dateController.text = 'Last 30 Days';
          break;
        case DateFilterType.customRange:
          if (range != null) {
            dateController.text = '${DateFormat('dd MMM yyyy').format(range.start)} - ${DateFormat('dd MMM yyyy').format(range.end)}';
          }
          break;
        case DateFilterType.specificDate:
          if (specificDate != null) {
            dateController.text = DateFormat('dd MMMM yyyy').format(specificDate);
          }
          break;
      }
    });
  }

  List<Map<String, dynamic>> getFilteredImages() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (currentFilter) {
      case DateFilterType.all:
        return images;
      case DateFilterType.today:
        return images.where((image) {
          final imageDate = DateTime(
              image['date'].year,
              image['date'].month,
              image['date'].day
          );
          return imageDate == today;
        }).toList();
      case DateFilterType.yesterday:
        final yesterday = today.subtract(const Duration(days: 1));
        return images.where((image) {
          final imageDate = DateTime(
              image['date'].year,
              image['date'].month,
              image['date'].day
          );
          return imageDate == yesterday;
        }).toList();
      case DateFilterType.last7Days:
        final sevenDaysAgo = today.subtract(const Duration(days: 7));
        return images.where((image) {
          final imageDate = DateTime(
              image['date'].year,
              image['date'].month,
              image['date'].day
          );
          return imageDate.isAfter(sevenDaysAgo) || imageDate == sevenDaysAgo;
        }).toList();
      case DateFilterType.last30Days:
        final thirtyDaysAgo = today.subtract(const Duration(days: 30));
        return images.where((image) {
          final imageDate = DateTime(
              image['date'].year,
              image['date'].month,
              image['date'].day
          );
          return imageDate.isAfter(thirtyDaysAgo) || imageDate == thirtyDaysAgo;
        }).toList();
      case DateFilterType.customRange:
        if (dateRange != null) {
          return images.where((image) {
            return image['date'].isAfter(dateRange!.start.subtract(const Duration(days: 1))) &&
                image['date'].isBefore(dateRange!.end.add(const Duration(days: 1)));
          }).toList();
        }
        return images;
      case DateFilterType.specificDate:
        if (filterDate != null) {
          return images.where((image) {
            final imageDate = DateTime(
                image['date'].year,
                image['date'].month,
                image['date'].day
            );
            final selectedDate = DateTime(
                filterDate!.year,
                filterDate!.month,
                filterDate!.day
            );
            return imageDate == selectedDate;
          }).toList();
        }
        return images;
    }
  }

  Future<void> downloadImage(String url) async {
    // Minta izin untuk akses penyimpanan
    if (await Permission.storage.request().isGranted) {
      try {
        // Nama file dari URL
        final fileName = url.split('/').last;

        // Path folder Downloads
        final downloadsDirectory = Directory('/storage/emulated/0/Download');

        if (!downloadsDirectory.existsSync()) {
          downloadsDirectory.createSync(recursive: true);
        }

        // Path lengkap file di Downloads
        final filePath = '${downloadsDirectory.path}/$fileName';

        // Unduh file dari URL
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          // Simpan file ke direktori Downloads
          final file = File(filePath);
          await file.writeAsBytes(response.bodyBytes);

          // Beri notifikasi ke user bahwa file telah tersimpan
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xff394867),
              content: Text("Image saved to Downloads: ${file.path}"),
            ),
          );
        } else {
          throw Exception("Failed to download image: ${response.statusCode}");
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xff394867),
            content: Text("Error downloading image: $e"),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xff394867),
          content: Text("Storage permission denied"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);

    final filteredImages = getFilteredImages();

    return Scaffold(
      backgroundColor: white,
      floatingActionButton: FloatingActionButton(
        onPressed: fetchImages,
        backgroundColor: navy,
        child: Image.asset('lib/assets/refresh.png', height: 20, color: white,),
      ),
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'STREET CAMERA',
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              children: [
                TextFormField(
                  style: TextStyle(
                    fontFamily: 'Louis',
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                  controller: dateController,
                  readOnly: true,
                  decoration: InputDecoration(
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: navy, width: 2),
                    ),
                    labelText: 'Select Date Filter',
                    labelStyle: TextStyle(
                      fontFamily: 'Louis',
                      color: navy,
                    ),
                    filled: true,
                    fillColor: grey.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: navy),
                    ),
                    suffixIcon: Icon(Icons.edit_calendar_rounded, color: navy),
                  ),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: white,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (context) => Container(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              title: Text('All Images', style: TextStyle(fontFamily: 'Louis', color: navy)),
                              onTap: () {
                                filterImagesByDate(DateFilterType.all);
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: Text('Today', style: TextStyle(fontFamily: 'Louis', color: navy)),
                              onTap: () {
                                filterImagesByDate(DateFilterType.today);
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: Text('Yesterday', style: TextStyle(fontFamily: 'Louis', color: navy)),
                              onTap: () {
                                filterImagesByDate(DateFilterType.yesterday);
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: Text('Last 7 Days', style: TextStyle(fontFamily: 'Louis', color: navy)),
                              onTap: () {
                                filterImagesByDate(DateFilterType.last7Days);
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: Text('Last 30 Days', style: TextStyle(fontFamily: 'Louis', color: navy)),
                              onTap: () {
                                filterImagesByDate(DateFilterType.last30Days);
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: Text('Custom Range', style: TextStyle(fontFamily: 'Louis', color: navy)),
                              onTap: () async {
                                Navigator.pop(context);
                                final range = await showDateRangePicker(
                                  context: context,
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime.now(),
                                  builder: (context, child) {
                                    return Theme(
                                      data: ThemeData(
                                        primaryColor: white,
                                        colorScheme: ColorScheme.light(
                                          primary: navy,
                                          onPrimary: white,
                                          onSurface: darkNavy,
                                        ),
                                      ),
                                      child: child!,
                                    );
                                  },
                                );
                                if (range != null) {
                                  filterImagesByDate(DateFilterType.customRange, range: range);
                                }
                              },
                            ),
                            ListTile(
                              title: Text('Specific Date', style: TextStyle(fontFamily: 'Louis', color: navy)),
                              onTap: () async {
                                Navigator.pop(context);
                                final selectedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime.now(),
                                  builder: (context, child) {
                                    return Theme(
                                      data: ThemeData(
                                        primaryColor: white,
                                        colorScheme: ColorScheme.light(
                                          primary: navy,
                                          onPrimary: white,
                                          onSurface: darkNavy,
                                        ),
                                      ),
                                      child: child!,
                                    );
                                  },
                                );
                                if (selectedDate != null) {
                                  filterImagesByDate(DateFilterType.specificDate, specificDate: selectedDate);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? Center(
              child: Lottie.asset('lib/assets/loading.json', height: 110),
            )
                : filteredImages.isEmpty
                ? Center(
              child: Text(
                'No images available.',
                style: TextStyle(
                  color: grey,
                  fontFamily: 'Louis',
                ),
              ),
            )
                : ListView.builder(
              itemCount: filteredImages.length,
              itemBuilder: (context, index) {
                final image = filteredImages[index];
                final formattedDate =
                DateFormat('MM/dd/yyyy, h:mm:ss a').format(image['date']);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.network(
                        image['url'],
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              color: navy,
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.error, color: darkNavy),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Added On: $formattedDate',
                                style: TextStyle(
                                    fontFamily: 'Louis',
                                    color: navy,
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '${image['size'].toStringAsFixed(2)} KB',
                                style: TextStyle(
                                  fontFamily: 'Louis',
                                  color: navy,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              downloadImage(image['url']);
                            },
                            icon: Image.asset(
                              'lib/assets/download.png',
                              height: 20,
                              color: navy,
                            ),
                            label: Text(
                              'Download',
                              style: TextStyle(
                                  color: navy,
                                  fontFamily: 'Louis',
                                  fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Divider(),
                    ],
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
