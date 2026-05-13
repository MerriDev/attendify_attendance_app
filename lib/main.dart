import 'package:flutter/material.dart';
import 'package:attendify_attendance_app/splash_screen.dart';

void main() {
  runApp(const Attendify());
}

class Attendify extends StatelessWidget {
  const Attendify({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: SplashScreen());
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Placeholder();
  }
}
