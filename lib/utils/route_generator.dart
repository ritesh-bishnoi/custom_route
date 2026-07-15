// import 'package:google_maps_flutter/google_maps_flutter.dart'; 
import 'dart:math';

import 'package:custom_route_app/models/my_latlng.dart';

class RouteGenerator {
  static double calculateDistance(MyLatLng start, MyLatLng end) {
    const R = 6371.0;
    double dLat = _deg2rad(end.latitude - start.latitude);
    double dLon = _deg2rad(end.longitude - start.longitude);
    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(start.latitude)) *
            cos(_deg2rad(end.latitude)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static double _deg2rad(double deg) => deg * (pi / 180.0);

  static MyLatLng getMidpoint(MyLatLng a, MyLatLng b) {
    return MyLatLng(
      (a.latitude + b.latitude) / 2,
      (a.longitude + b.longitude) / 2,
    );
  }

  static Future<List<MyLatLng>> generateCustomRoute(
      MyLatLng start, MyLatLng end, double targetDistanceKm) async {
    double directDistance = calculateDistance(start, end);

    if (directDistance >= targetDistanceKm) return [start, end];

    double extraDistanceNeeded = targetDistanceKm - directDistance;
    double offset = extraDistanceNeeded / 2 / 111;

    MyLatLng mid = getMidpoint(start, end);
    MyLatLng detour = MyLatLng(mid.latitude + offset, mid.longitude + offset);

    return [start, detour, end];
  }
}
