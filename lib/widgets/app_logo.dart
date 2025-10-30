import 'package:flutter/material.dart';

// A reusable widget for the "Gymalyze" text logo.
// It takes an optional color and font size so we can customize it
// for different screens and backgrounds.
class AppLogo extends StatelessWidget {
  final Color color;
  final double fontSize;

  const AppLogo({
    super.key,
    // We default to a dark color, which is good for light backgrounds like AppBars.
    this.color = Colors.black87,
    this.fontSize = 43.0,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      'Gymalyze',
      textAlign: TextAlign.center,
      style: TextStyle(
        // Note: To use the actual 'Montserrat' font, it must be added to the project's
        // assets (pubspec.yaml and a fonts folder). For now, this will use a
        // standard system font that looks very similar.
        fontFamily: 'Montserrat',
        fontWeight: FontWeight.bold,
        fontSize: fontSize,
        color: color,
      ),
    );
  }
}