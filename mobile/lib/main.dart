
import 'package:flutter/material.dart';
import 'screens/login.dart';

// Entry point of the application.
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Application name.
      title: 'Campus Connect',

      // Removes the debug banner.
      debugShowCheckedModeBanner: false,

      // Application theme.
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),

      // First screen displayed.
      home: const LoginScreen(),
    );
  }
}
