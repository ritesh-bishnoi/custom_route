import 'package:flutter/material.dart';
import 'home_screen.dart';

void main() {
  runApp(const CustomRouteApp());
}

class CustomRouteApp extends StatelessWidget {
  const CustomRouteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Custom Route Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const HomeScreen(),
    );
  }
}
