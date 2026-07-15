// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:mapbox_gl/mapbox_gl.dart';
// import 'package:custom_route_app/services/location_service.dart';
// import 'package:custom_route_app/utils/route_generator.dart';
// import 'package:custom_route_app/models/my_latlng.dart';

// class MapboxPage extends StatefulWidget {
//   const MapboxPage({super.key});

//   @override
//   State<MapboxPage> createState() => _MapboxPageState();
// }

// class _MapboxPageState extends State<MapboxPage> {
//   MapboxMapController? _controller;
//   LatLng? _startPoint;
//   LatLng? _endPoint;
//   double desiredDistance = 10.0;

//   @override
//   void initState() {
//     super.initState();
//     _initLocation();
//   }

//   Future<void> _initLocation() async {
//     final position = await LocationService.getCurrentLocation();
//     setState(() {
//       _startPoint = LatLng(position.latitude, position.longitude);
//     });
//   }

//   void _onMapTap(Point<double> point, LatLng tappedLatLng) async {
//     if (_startPoint == null) return;

//     setState(() {
//       _endPoint = tappedLatLng;
//     });

//     final route = await RouteGenerator.generateCustomRoute(
//       MyLatLng(_startPoint!.latitude, _startPoint!.longitude),
//       MyLatLng(_endPoint!.latitude, _endPoint!.longitude),
//       desiredDistance,
//     );

//     final mapboxRoute = route.map((e) => LatLng(e.latitude, e.longitude)).toList();

//     _controller?.clearLines();

//     _controller?.addLine(
//       LineOptions(
//         geometry: mapboxRoute,
//         lineColor: "#007AFF",
//         lineWidth: 5.0,
//       ),
//     );

//     _controller?.animateCamera(
//       CameraUpdate.newLatLngBounds(_getBounds(mapboxRoute), left: 50, top: 50, right: 50, bottom: 50),
//     );
//   }

//   LatLngBounds _getBounds(List<LatLng> points) {
//     final swLat = points.map((p) => p.latitude).reduce((a, b) => a < b ? a : b);
//     final swLng = points.map((p) => p.longitude).reduce((a, b) => a < b ? a : b);
//     final neLat = points.map((p) => p.latitude).reduce((a, b) => a > b ? a : b);
//     final neLng = points.map((p) => p.longitude).reduce((a, b) => a > b ? a : b);
//     return LatLngBounds(
//       southwest: LatLng(swLat, swLng),
//       northeast: LatLng(neLat, neLng),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return _startPoint == null
//         ? const Center(child: CircularProgressIndicator())
//         : MapboxMap(
//             accessToken: "YOUR_MAPBOX_ACCESS_TOKEN",
//             initialCameraPosition: CameraPosition(target: _startPoint!, zoom: 14),
//             onMapCreated: (controller) => _controller = controller,
//             onMapClick: _onMapTap,
//             myLocationEnabled: true,
//             myLocationTrackingMode: MyLocationTrackingMode.Tracking,
//           );
//   }
// }
