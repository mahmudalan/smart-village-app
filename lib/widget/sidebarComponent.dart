import 'package:flutter/material.dart';

class SidebarComponent extends StatelessWidget {
  String imagePath;
  String title;
  final Widget Function() pageRoute;
  SidebarComponent({super.key, required this.imagePath, required this.title, required this.pageRoute});

  @override
  Widget build(BuildContext context) {
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      decoration: BoxDecoration(
        color: grey,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Image.asset(
            imagePath,
            height: 20,
            color: white,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Louis',
            fontWeight: FontWeight.bold,
            color: navy,
            fontSize: 15,
          ),
        ),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context)=> pageRoute()));
        },
      ),
    );
  }
}

