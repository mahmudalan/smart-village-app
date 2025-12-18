import 'package:flutter/material.dart';

class LampWidget extends StatelessWidget {
  final String title;
  final Color color;
  final ValueNotifier<String> notifier;
  final VoidCallback onToggle;

  const LampWidget({
    super.key,
    required this.title,
    required this.color,
    required this.notifier,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width/2-35,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xffF1F6F9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Image.asset(
                    'lib/assets/lampu.png',
                    height: 25,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Louis',
                  fontWeight: FontWeight.bold,
                  color: Color(0xff394867),
                  fontSize: 20,
                ),
              ),
              ValueListenableBuilder<String>(
                valueListenable: notifier,
                builder: (context, value, child) {
                  return Text(
                    value,
                    style: const TextStyle(
                      fontFamily: 'Louis',
                      color: Color(0xff9BA4B5),
                      fontSize: 16,
                    ),
                  );
                },
              ),
            ],
          ),
          ValueListenableBuilder<String>(
            valueListenable: notifier,
            builder: (context, value, child) {
              return Transform.scale(
                scale: 0.8,
                child: Switch(
                  inactiveThumbColor: Colors.grey,
                  inactiveTrackColor: Colors.grey.withOpacity(0.3),
                  activeColor: const Color(0xff212A3E),
                  activeTrackColor: const Color(0xff394867),
                  value: value == "ON",
                  onChanged: (_) => onToggle(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}