import 'package:flutter/material.dart';

class JobInfoTag extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const JobInfoTag({super.key, required this.icon, required this.text, this.color = Colors.black54});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
        const SizedBox(width: 15),
      ],
    );
  }
}