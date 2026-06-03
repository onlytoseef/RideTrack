import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ridetrack/dummy_data/dummy_data.dart';
import 'package:ridetrack/utils/geo.dart';

class TrackingState {
  final LatLng busPosition;
  final LatLng userPosition;
  final List<LatLng> routePath;
  final double heading;
  final String etaLabel;
  final int etaMinutes;
  final bool isActive;

  const TrackingState({
    required this.busPosition,
    required this.userPosition,
    required this.routePath,
    required this.heading,
    required this.etaLabel,
    required this.etaMinutes,
    required this.isActive,
  });

  TrackingState copyWith({
    LatLng? busPosition,
    LatLng? userPosition,
    List<LatLng>? routePath,
    double? heading,
    String? etaLabel,
    int? etaMinutes,
    bool? isActive,
  }) {
    return TrackingState(
      busPosition: busPosition ?? this.busPosition,
      userPosition: userPosition ?? this.userPosition,
      routePath: routePath ?? this.routePath,
      heading: heading ?? this.heading,
      etaLabel: etaLabel ?? this.etaLabel,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      isActive: isActive ?? this.isActive,
    );
  }
}

class TrackingController extends StateNotifier<TrackingState> {
  TrackingController()
      : super(
          TrackingState(
            busPosition: DummyData.primaryRoutePath.first,
            userPosition: DummyData.userLocation,
            routePath: DummyData.primaryRoutePath,
            heading: 0,
            etaLabel: DummyData.etas.first.label,
            etaMinutes: DummyData.etas.first.minutes,
            isActive: true,
          ),
        ) {
    _startTicker();
  }

  Timer? _timer;
  int _segmentIndex = 0;
  double _segmentT = 0;
  int _etaIndex = 0;
  int _tick = 0;

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 900), (timer) {
      _advance();
    });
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

    _tick++;
    if (_tick % 6 == 0) {
      _etaIndex = (_etaIndex + 1) % DummyData.etas.length;
    }

    final eta = DummyData.etas[_etaIndex];

    state = state.copyWith(
      busPosition: position,
      heading: heading,
      etaLabel: eta.label,
      etaMinutes: eta.minutes,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final trackingProvider = StateNotifierProvider<TrackingController, TrackingState>(
  (ref) => TrackingController(),
);
