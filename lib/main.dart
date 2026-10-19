import 'package:flutter/material.dart';
import 'login_screen.dart';

// Every Dart program starts at main()
void main() {
  runApp(const MediBriefApp());
}

// The app itself. It sets a blue theme and says
// "start on the login screen".
class MediBriefApp extends StatelessWidget {
  const MediBriefApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediBrief',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const LoginScreen(),
    );
  }
}