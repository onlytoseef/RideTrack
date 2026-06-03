import 'package:flutter/material.dart';

class BusRoute {
  final String id;
  final String name;
  final String from;
  final String to;
  final int stops;
  final int durationMinutes;
  final Color color;

  const BusRoute({
    required this.id,
    required this.name,
    required this.from,
    required this.to,
    required this.stops,
    required this.durationMinutes,
    required this.color,
  });
}
