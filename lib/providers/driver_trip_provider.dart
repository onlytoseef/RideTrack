import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ridetrack/dummy_data/dummy_data.dart';
import 'package:ridetrack/utils/geo.dart';

class DriverTripState {
  final bool isRunning;
  final LatLng currentLocation;
  final List<LatLng> routePath;
  final double heading;

  const DriverTripState({
    required this.isRunning,
    required this.currentLocation,
    required this.routePath,
    required this.heading,
  });

  DriverTripState copyWith({
    bool? isRunning,
    LatLng? currentLocation,
    List<LatLng>? routePath,
    double? heading,
  }) {
    return DriverTripState(
      isRunning: isRunning ?? this.isRunning,
      currentLocation: currentLocation ?? this.currentLocation,
      routePath: routePath ?? this.routePath,
      heading: heading ?? this.heading,
    );
  }
}

class DriverTripController extends StateNotifier<DriverTripState> {
  DriverTripController()
      : super(
          DriverTripState(
            isRunning: false,
            currentLocation: DummyData.primaryRoutePath.first,
            routePath: DummyData.primaryRoutePath,
            heading: 0,
          ),
        );

  Timer? _timer;
  int _segmentIndex = 0;
  double _segmentT = 0;

  void startTrip() {
    if (state.isRunning) return;
    state = state.copyWith(isRunning: true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      _advance();
    });
  }

  void stopTrip() {
    _timer?.cancel();
    state = state.copyWith(
      isRunning: false,
      currentLocation: DummyData.primaryRoutePath.first,
      heading: 0,
    );
    _segmentIndex = 0;
    _segmentT = 0;
  }

  void _advance() {
    final path = state.routePath;
    if (path.length < 2) return;

    _segmentT += 0.06;
    if (_segmentT >= 1) {
      _segmentT = 0;
      _segmentIndex = (_segmentIndex + 1) % (path.length - 1);
    }

    final start = path[_segmentIndex];
    final end = path[_segmentIndex + 1];
    final position = GeoUtils.lerpLatLng(start, end, _segmentT);
    final heading = GeoUtils.bearing(start, end);

    state = state.copyWith(
      currentLocation: position,
      heading: heading,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final driverTripProvider = StateNotifierProvider<DriverTripController, DriverTripState>(
  (ref) => DriverTripController(),
);
