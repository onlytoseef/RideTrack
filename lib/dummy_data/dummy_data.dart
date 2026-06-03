import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ridetrack/models/bus.dart';
import 'package:ridetrack/models/bus_route.dart';
import 'package:ridetrack/models/driver.dart';
import 'package:ridetrack/models/eta.dart';

class DummyData {
  static const LatLng userLocation = LatLng(37.7766, -122.4175);

  static const List<LatLng> primaryRoutePath = [
    LatLng(37.7797, -122.4292),
    LatLng(37.7769, -122.4242),
    LatLng(37.7728, -122.4194),
    LatLng(37.7681, -122.4121),
    LatLng(37.7644, -122.4051),
    LatLng(37.7618, -122.3982),
    LatLng(37.7599, -122.3921),
    LatLng(37.7584, -122.3866),
  ];

  static const List<BusRoute> routes = [
    BusRoute(
      id: 'rt-01',
      name: 'Market Express',
      from: 'Civic Center',
      to: 'Mission Bay',
      stops: 8,
      durationMinutes: 22,
      color: Color(0xFF0B7D7B),
    ),
    BusRoute(
      id: 'rt-02',
      name: 'Harbor Loop',
      from: 'Pier 39',
      to: 'Oracle Park',
      stops: 11,
      durationMinutes: 28,
      color: Color(0xFF1E40AF),
    ),
    BusRoute(
      id: 'rt-03',
      name: 'Sunset Glide',
      from: 'Outer Sunset',
      to: 'Downtown',
      stops: 10,
      durationMinutes: 30,
      color: Color(0xFFFFB347),
    ),
  ];

  static const List<Bus> buses = [
    Bus(
      id: 'bus-101',
      name: 'RideTrack One',
      routeId: 'rt-01',
      driverName: 'Ava Chen',
      occupancy: 18,
      status: 'On Time',
      capacity: 40,
      schedule: ['2026-05-31T08:00:00', '2026-05-31T08:20:00'],
    ),
    Bus(
      id: 'bus-204',
      name: 'CityPulse',
      routeId: 'rt-02',
      driverName: 'Noah Park',
      occupancy: 26,
      status: 'Approaching Stop',
      capacity: 36,
      schedule: ['2026-05-31T09:00:00', '2026-05-31T09:30:00'],
    ),
    Bus(
      id: 'bus-319',
      name: 'NightWave',
      routeId: 'rt-03',
      driverName: 'Lina Cruz',
      occupancy: 12,
      status: 'Delayed 3 min',
      capacity: 30,
      schedule: ['2026-05-31T22:00:00', '2026-05-31T22:30:00'],
    ),
  ];

  static const List<Driver> drivers = [
    Driver(id: 'drv-1', name: 'Ava Chen', rating: 4.9, busId: 'bus-101'),
    Driver(id: 'drv-2', name: 'Noah Park', rating: 4.7, busId: 'bus-204'),
    Driver(id: 'drv-3', name: 'Lina Cruz', rating: 4.8, busId: 'bus-319'),
  ];

  static const List<Eta> etas = [
    Eta(routeId: 'rt-01', label: 'Next bus', minutes: 3),
    Eta(routeId: 'rt-01', label: 'Following bus', minutes: 9),
    Eta(routeId: 'rt-02', label: 'Next bus', minutes: 5),
    Eta(routeId: 'rt-03', label: 'Next bus', minutes: 7),
  ];
}
