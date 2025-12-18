import 'package:flutter/material.dart';

class MyContact extends StatelessWidget {
  final String imagePath1;
  final String imagePath2;
  final String name1;
  final String name2;
  final String content1;
  final String content2;

  const MyContact({
    super.key,
    required this.imagePath1,
    required this.imagePath2,
    required this.name1,
    required this.name2,
    required this.content1,
    required this.content2,
  });

  @override
  Widget build(BuildContext context) {
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);
    return Row(
      children: [
        Container(
          margin: const EdgeInsets.only(left: 15, right: 5),
          height: 150,
          width: (MediaQuery.of(context).size.width - 40) / 2,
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(imagePath1, color: grey, height: 40,),
              const SizedBox(height: 10,),
              Text(
                name1,
                style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Louis',
                    fontSize: 20
                ),
              ),
              Text(
                content1,
                style: TextStyle(
                  color: grey,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Louis',
                ),
              )
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(right: 15, left: 5),
          height: 150,
          width: (MediaQuery.of(context).size.width - 40) / 2,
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(imagePath2, color: grey, height: 40,),
              const SizedBox(height: 10,),
              Text(
                name2,
                style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Louis',
                    fontSize: 20
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Text(
                  textAlign: TextAlign.center,
                  content2,
                  style: TextStyle(
                    color: grey,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Louis',
                  ),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }
}

