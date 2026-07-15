import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:custom_route_app/services/location_service.dart';
import 'package:custom_route_app/utils/route_generator.dart';
import 'package:custom_route_app/models/my_latlng.dart';

class GoogleMapPage extends StatefulWidget {
  const GoogleMapPage({super.key});

  @override
  State<GoogleMapPage> createState() => _GoogleMapPageState();
}

class _GoogleMapPageState extends State<GoogleMapPage> {
  final Completer<GoogleMapController> _controller = Completer();
  final TextEditingController _distanceController = TextEditingController();

  LatLng? _startPoint;
  LatLng? _endPoint;
  Set<Polyline> _polylines = {};
  double? _customDistanceKm;
  String _distanceText = '';

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    final position = await LocationService.getCurrentLocation();
    setState(() {
      _startPoint = LatLng(position.latitude, position.longitude);
    });
  }

  void _onMapTapped(LatLng tappedPoint) async {
    if (_startPoint == null) {
      setState(() => _startPoint = tappedPoint);
      return;
    }

    setState(() => _endPoint = tappedPoint);
    await _drawNormalRoute();
  }

  Future<void> _drawNormalRoute() async {
    if (_startPoint == null || _endPoint == null) return;

    final route = [_startPoint!, _endPoint!];
    final distance = _calculateDistance(_startPoint!, _endPoint!);

    setState(() {
      _polylines = {
        Polyline(
          polylineId: const PolylineId('default_route'),
          color: Colors.grey,
          width: 4,
          points: route,
        ),
      };
      _distanceText = 'Distance: ${distance.toStringAsFixed(2)} km';
    });

    final controller = await _controller.future;
    controller.animateCamera(
      CameraUpdate.newLatLngBounds(_getBounds(route), 50),
    );
  }

  Future<void> _drawCustomRoute() async {
    if (_startPoint == null || _endPoint == null || _customDistanceKm == null) return;

    final route = await RouteGenerator.generateCustomRoute(
      MyLatLng(_startPoint!.latitude, _startPoint!.longitude),
      MyLatLng(_endPoint!.latitude, _endPoint!.longitude),
      _customDistanceKm!,
    );

    final polyPoints = route.map((e) => LatLng(e.latitude, e.longitude)).toList();
    final totalDistance = _calculateRouteDistance(polyPoints);

    setState(() {
      _polylines = {
        Polyline(
          polylineId: const PolylineId('custom_route'),
          color: Colors.blue,
          width: 5,
          points: polyPoints,
        ),
      };
      _distanceText = 'Custom Route Distance: ${totalDistance.toStringAsFixed(2)} km';
    });
  }

  double _calculateDistance(LatLng start, LatLng end) {
    const double earthRadius = 6371; // in km
    final dLat = _deg2rad(end.latitude - start.latitude);
    final dLng = _deg2rad(end.longitude - start.longitude);
    final a =
        (sin(dLat / 2) * sin(dLat / 2)) + cos(_deg2rad(start.latitude)) * cos(_deg2rad(end.latitude)) * (sin(dLng / 2) * sin(dLng / 2));
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _calculateRouteDistance(List<LatLng> points) {
    double distance = 0;
    for (int i = 0; i < points.length - 1; i++) {
      distance += _calculateDistance(points[i], points[i + 1]);
    }
    return distance;
  }

  double _deg2rad(double deg) => deg * (pi / 180);

  LatLngBounds _getBounds(List<LatLng> points) {
    final southwestLat = points.map((p) => p.latitude).reduce((a, b) => a < b ? a : b);
    final southwestLng = points.map((p) => p.longitude).reduce((a, b) => a < b ? a : b);
    final northeastLat = points.map((p) => p.latitude).reduce((a, b) => a > b ? a : b);
    final northeastLng = points.map((p) => p.longitude).reduce((a, b) => a > b ? a : b);

    return LatLngBounds(
      southwest: LatLng(southwestLat, southwestLng),
      northeast: LatLng(northeastLat, northeastLng),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                controller: _distanceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Custom Distance (km)'),
                onSubmitted: (value) async {
                  final input = double.tryParse(value);
                  if (input != null) {
                    setState(() => _customDistanceKm = input);
                    await _drawCustomRoute();
                  }
                },
              ),
            ),
            Text(
              _distanceText,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: _startPoint == null
                  ? const Center(child: CircularProgressIndicator())
                  : GoogleMap(
                      initialCameraPosition: CameraPosition(target: _startPoint!, zoom: 14),
                      myLocationEnabled: true,
                      polylines: _polylines,
                      onTap: _onMapTapped,
                      onMapCreated: (controller) => _controller.complete(controller),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
