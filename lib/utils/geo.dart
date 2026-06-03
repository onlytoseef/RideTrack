import 'dart:math';
import 'dart:ui';

import 'package:google_maps_flutter/google_maps_flutter.dart';

class GeoUtils {
  static LatLng lerpLatLng(LatLng start, LatLng end, double t) {
    return LatLng(
      lerpDouble(start.latitude, end.latitude, t) ?? start.latitude,
      lerpDouble(start.longitude, end.longitude, t) ?? start.longitude,
    );
  }

  static double bearing(LatLng start, LatLng end) {
    final startLat = _toRad(start.latitude);
    final startLng = _toRad(start.longitude);
    final endLat = _toRad(end.latitude);
    final endLng = _toRad(end.longitude);
    final dLng = endLng - startLng;

    final y = sin(dLng) * cos(endLat);
    final x = cos(startLat) * sin(endLat) -
        sin(startLat) * cos(endLat) * cos(dLng);
    final brng = atan2(y, x);
    return (brng * 180 / pi + 360) % 360;
  }

  static double _toRad(double degree) => degree * pi / 180;
}
