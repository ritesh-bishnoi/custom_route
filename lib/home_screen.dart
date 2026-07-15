import 'package:flutter/material.dart';
import 'google_map_page.dart';
// import 'mapbox_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Custom Routing'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Google Maps'),
              // Tab(text: 'Mapbox'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            GoogleMapPage(),
            // CircularProgressIndicator()
            // MapboxPage(),
          ],
        ),
      ),
    );
  }
}
