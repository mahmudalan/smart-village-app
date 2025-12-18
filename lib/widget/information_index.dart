import 'package:flutter/material.dart';

class InformationIndex extends StatelessWidget {
  final String index;
  final Color color;
  final String range;
  const InformationIndex({
    super.key,
    required this.index,
    required this.color,
    required this.range,
  });

  @override
  Widget build(BuildContext context) {
    Color darkNavy = const Color(0xff212A3E);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);
    return Container(
      padding: const EdgeInsets.all(5),
      height: 110,
      width: 75,
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: darkNavy,
              borderRadius: BorderRadius.circular(25)
            ),
            child: Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(25)
              ),
            ),
          ),
          Text(index,textAlign: TextAlign.center,style: TextStyle(color: grey, fontFamily: 'Louis', fontWeight: FontWeight.bold, fontSize: 13),),
          Text(range, style: TextStyle(color: grey, fontFamily: 'Louis', fontSize: 13),)
        ],
      ),
    );
  }
}
