import 'package:flutter/material.dart';

class MyTextfield extends StatelessWidget {
  final TextEditingController textController;
  final String imagepath;
  final String name;
  const MyTextfield({super.key, required this.imagepath, required this.textController, required this.name});

  @override
  Widget build(BuildContext context) {
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);
    Color darkNavy = const Color(0xff212A3E);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: Row(
            children: [
              Image.asset(imagepath, height: 20, color: darkNavy,),
              const SizedBox(width: 10,),
              Text(name, style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Louis',
                  fontSize: 16,
                  color: darkNavy
              ),)
            ],
          ),
        ),
        const SizedBox(height: 5,),
        TextField(
          controller: textController,
          cursorColor: navy,
          style: TextStyle(
              color: navy,
              fontFamily: 'Louis'
          ),
          decoration: InputDecoration(
            enabled: true,
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                    color: navy,
                    width: 2
                )
            ),
            fillColor: white,
            filled: true,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: grey),
            ),
          ),
        ),
      ],
    );
  }
}

