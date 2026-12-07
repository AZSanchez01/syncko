import 'package:flutter/material.dart';

class AppPageTitle extends StatelessWidget {
  final String text;

  const AppPageTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontWeight: FontWeight.bold));
  }
}
