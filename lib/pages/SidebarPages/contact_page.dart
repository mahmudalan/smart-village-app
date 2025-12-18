import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_city/widget/contact.dart';
import 'package:smart_city/widget/textfield.dart';
import '../../widget/image_appbar.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  // Lokasi marker
  final LatLng _location = const LatLng(-6.3456627, 106.8523964);

  void postMessage() async {
    try {
      await FirebaseFirestore.instance.collection('emailFromUser').add({
        'Full Name' : _usernameController.text,
        'Email': _emailController.text,
        'Subject': _subjectController.text,
        'Message': _messageController.text,
        'timestamp': FieldValue.serverTimestamp(),
      });

      _usernameController.clear();
      _emailController.clear();
      _subjectController.clear();
      _messageController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xff394867),
          content: Text('Message successfully submitted!'),
        ),
      );
    }catch (e){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xff394867),
          content: Text('There is an error: $e'),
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
                    image: AssetImage('lib/assets/wpp3.jpg'),
                    opacity: 0.6,
                    fit: BoxFit.cover,
                  ),
                ),
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'CONTACT US',
                          style: TextStyle(
                              fontSize: 45,
                              fontWeight: FontWeight.bold,
                              color: navy,
                              fontFamily: 'Louis'),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Our team of customer care\nis ready to hear from you.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 16,
                              color: darkNavy,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Louis'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: grey,
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Text(
                      "Let's Talk With Us",
                      style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: navy,
                          fontFamily: 'Louis'),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Got a question about Smart Village? Are you interested in partnering with us? Have some suggestions or just want to say hi? Contact us :',
                      textAlign: TextAlign.justify,
                      style: TextStyle(color: white, fontFamily: 'Louis'),
                    ),
                    const SizedBox(height: 15),
                    MyTextfield(
                        imagepath: 'lib/assets/id-card.png',
                        textController: _usernameController,
                        name: 'Full Name'),
                    const SizedBox(height: 10),
                    MyTextfield(
                        imagepath: 'lib/assets/email.png',
                        textController: _emailController,
                        name: 'Email'),
                    const SizedBox(height: 10),
                    MyTextfield(
                        imagepath: 'lib/assets/tag.png',
                        textController: _subjectController,
                        name: 'Subject'),
                    const SizedBox(height: 10),
                    MyTextfield(
                        imagepath: 'lib/assets/message.png',
                        textController: _messageController,
                        name: 'Message'),
                    const SizedBox(
                      height: 20,
                    ),
                    ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: navy,
                          minimumSize: const Size(100, 50),
                        ),
                        onPressed: () {postMessage();},
                        child: Center(
                            child: Text('Send Now',
                                style: TextStyle(
                                    color: white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    fontFamily: 'Louis'
                                )
                            )
                        )
                    ),
                  ],
                ),
              ),
            ),
            const MyContact(
                imagePath1: 'lib/assets/call.png',
                imagePath2: 'lib/assets/wa.png',
                name1: 'Phone',
                name2: 'Whatsapp',
                content1: '+62 851-7243-0073',
                content2: '+62 851-7243-0073'),
            const SizedBox(height: 10),
            const MyContact(
                imagePath1: 'lib/assets/email.png',
                imagePath2: 'lib/assets/location.png',
                name1: 'Email',
                name2: 'Office',
                content1: 'smartvillage@gmail.com',
                content2: 'Taman Indah 1 Street, Tugu, Cimanggis, Depok.'),
            const SizedBox(height: 10),
            // Peta OpenStreetMap
            // Peta OpenStreetMap
            Container(
              height: 300,
              width: MediaQuery.of(context).size.width - 30,
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: white,
                border: Border.all(color: grey),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
                borderRadius: BorderRadius.circular(15),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: _location,
                    initialZoom: 16.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                      subdomains: const ['a', 'b', 'c'],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _location,
                          width: 80,
                          height: 80,
                          child: const Icon(
                            Icons.location_on_rounded,
                            size: 40,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Container(
              padding: const EdgeInsets.all(10),
              height: 130,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: darkNavy,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PAGES', style: TextStyle(
                        fontFamily: 'Louis',
                        color: white,
                        fontWeight: FontWeight.bold
                      ),),
                      Text('DASHBOARD\nAIR QUALITY\nLIGHT STREET\nCOMMUNITY',
                        textAlign: TextAlign.justify,
                        style: TextStyle(
                            color: grey,
                            fontFamily: 'Louis'
                        ),
                      )
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('GET IN TOUCH', style: TextStyle(
                          fontFamily: 'Louis',
                          color: white,
                          fontWeight: FontWeight.bold
                      ),),
                      Row(
                        children: [
                          Image.asset('lib/assets/email.png', height: 15, color: grey,),
                          const SizedBox(width: 5,),
                          Text('smartvillage@gmail.com',
                            style: TextStyle(
                              fontFamily: 'Louis',
                              color: grey,
                          ),)
                        ],
                      ),
                      Row(
                        children: [
                          Image.asset('lib/assets/wa.png', height: 15, color: grey,),
                          const SizedBox(width: 5,),
                          Text('+62 851-7243-0073',
                            style: TextStyle(
                                fontFamily: 'Louis',
                                color: grey,
                            ),)
                        ],
                      ),
                      Row(
                        children: [
                          Image.asset('lib/assets/location.png', height: 15, color: grey,),
                          const SizedBox(width: 5,),
                          Text('Cimanggis, Depok. West Java',
                            style: TextStyle(
                                fontFamily: 'Louis',
                                color: grey,
                            ),)
                        ],
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}