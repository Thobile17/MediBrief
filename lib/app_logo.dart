import 'package:flutter/material.dart';

// The MediBrief logo. Used on the splash, login and home screens.
// If the image file cannot be found, a plain icon is shown instead

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 80});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/medibrief_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Logo error: $error');
        return Icon(
          Icons.medical_services_outlined,
          size: size * 0.8,
          color: Colors.blue.shade700,
        );
      },
    );
  }
}