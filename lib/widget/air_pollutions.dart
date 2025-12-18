import 'package:flutter/material.dart';

class AirPollutions extends StatelessWidget {
  final String name;
  final String value;
  const AirPollutions({super.key, required this.name, required this.value});

  @override
  Widget build(BuildContext context) {
    Color white = const Color(0xffF1F6F9);
    Color grey = const Color(0xff9BA4B5);
    return Column(
      children: [
        Text(name, style: TextStyle(
            fontFamily: 'Louis',
            color: white,
            fontWeight: FontWeight.bold
        ),),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Louis',
            color: grey,
          ),
        ),
      ],
    );
  }
}

