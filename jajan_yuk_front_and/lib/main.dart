import 'package:flutter/material.dart';
import 'package:jajan_yuk_front_and/screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // HILANGKAN BANNER DEBUG
      title: 'jajan yuk',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily:
            'Poppins', // Sdh tersetting default jk nanti pakai package google_fonts
      ),
      home: const HomeScreen(),
    );
  }
}
