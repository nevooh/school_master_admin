import 'package:flutter/material.dart';
import 'screens/login_screen.dart'; // Pointing to your login UI

void main() {
  runApp(const SchoolOSApp());
}

class SchoolOSApp extends StatelessWidget {
  const SchoolOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'School OS Master Admin',
      debugShowCheckedModeBanner: false, // Removes that "Debug" ribbon
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true, // Makes it look modern
      ),
      // The app starts at the Login Screen
      home: LoginScreen(),
    );
  }
}