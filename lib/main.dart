import 'package:flutter/material.dart';
import 'screens/login_screen.dart'; // Import our new screen

void main() {
  runApp(const SentryAfricaApp());
}

class SentryAfricaApp extends StatelessWidget {
  const SentryAfricaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SentryAfrica',
      debugShowCheckedModeBanner: false, // Removes the "Debug" banner
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const LoginScreen(), // Set LoginScreen as the starter
    );
  }
}