import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridetrack/models/assigned_bus.dart';
import 'package:ridetrack/models/admin_driver.dart';
import 'package:ridetrack/models/admin_stats.dart';
import 'package:ridetrack/models/bus.dart';
import 'package:ridetrack/models/bus_route.dart';
import 'package:ridetrack/models/dashboard_summary.dart';
import 'package:ridetrack/services/api_client.dart';
import 'package:ridetrack/utils/app_colors.dart';

class DataService {
  DataService(this.client);

  final ApiClient client;

  Future<List<BusRoute>> fetchRoutes() async {
    final payload = await client.get('/api/routes');
    final data = (payload['data'] as List<dynamic>?) ?? [];
    final colors = [
      AppColors.brandPrimary,
      AppColors.brandSecondary,
      AppColors.brandAccent,
    ];

    return data.asMap().entries.map((entry) {
      final index = entry.key;
      final json = entry.value as Map<String, dynamic>;
      final stops = (json['stops'] as List<dynamic>?) ?? [];
      return BusRoute(
        id: json['_id']?.toString() ?? '',
        name: json['routeName']?.toString() ?? 'Route',
        from: json['startLocation']?.toString() ?? '-',
        to: json['endLocation']?.toString() ?? '-',
        stops: stops.length,
        durationMinutes: (json['estimatedTime'] as num?)?.toInt() ?? 0,
        color: colors[index % colors.length],
      );
    }).toList();
  }

  Future<List<Bus>> fetchBuses() async {
    final payload = await client.get('/api/buses');
    final data = (payload['data'] as List<dynamic>?) ?? [];
    return data.map((entry) {
      final json = entry as Map<String, dynamic>;
      final driver = json['driver'] as Map<String, dynamic>?;
      final route = json['currentRoute'] as Map<String, dynamic>?;
      final schedule = (json['schedule'] as List<dynamic>?) ?? [];
      return Bus(
        id: json['_id']?.toString() ?? '',
        name: json['busNumber']?.toString() ?? 'Bus',
        routeId: route?['_id']?.toString() ?? '',
        driverName: driver?['name']?.toString() ?? 'Unassigned',
        occupancy: 0,
        status: json['status']?.toString() ?? 'Idle',
        capacity: (json['capacity'] as num?)?.toInt() ?? 0,
        schedule: schedule.map((item) => item.toString()).toList(),
      );
    }).toList();
  }

  Future<DashboardSummary> fetchDashboard() async {
    final payload = await client.get('/api/dashboard');
    final data = payload['data'] as Map<String, dynamic>;
    return DashboardSummary.fromJson(data['metrics'] as Map<String, dynamic>);
  }

  Future<AssignedBus> fetchAssignedBus() async {
    final payload = await client.get('/api/driver/assigned');
    final data = payload['data'] as Map<String, dynamic>;
    return AssignedBus.fromJson(data);
  }

  Future<AdminStats> fetchAdminStats() async {
    final payload = await client.get('/api/admin/stats');
    final data = payload['data'] as Map<String, dynamic>;
    return AdminStats.fromJson(data);
  }

  Future<List<AdminDriver>> fetchDrivers() async {
    final payload = await client.get('/api/admin/drivers');
    final data = (payload['data'] as List<dynamic>?) ?? [];
    return data
        .map((entry) => AdminDriver.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<void> updateDriver({
    required String id,
    required String name,
    required String email,
    String? password,
  }) async {
    await client.put('/api/admin/driver/$id', {
      'name': name,
      'email': email,
      if (password != null && password.isNotEmpty) 'password': password,
    });
  }

  Future<void> deleteDriver(String id) async {
    await client.delete('/api/admin/driver/$id');
  }

  Future<void> createDriver({
    required String name,
    required String email,
    required String password,
  }) async {
    await client.post('/api/admin/driver', {
      'name': name,
      'email': email,
      'password': password,
    });
  }

  Future<void> createBus({
    required String busNumber,
    required List<String> schedule,
    required int capacity,
  }) async {
    await client.post('/api/admin/bus', {
      'busNumber': busNumber,
      'schedule': schedule,
      'capacity': capacity,
    });
  }

  Future<void> createRoute({
    required String routeName,
    required String startLocation,
    required String endLocation,
  }) async {
    await client.post('/api/admin/route', {
      'routeName': routeName,
      'startLocation': startLocation,
      'endLocation': endLocation,
    });
  }

  Future<void> assignDriver({
    required String busId,
    required String driverId,
    required String routeId,
    required List<String> schedule,
  }) async {
    await client.post('/api/admin/assign-driver', {
      'busId': busId,
      'driverId': driverId,
      'routeId': routeId,
      'schedule': schedule,
    });
  }
}

final dataServiceProvider = Provider<DataService>(
  (ref) => DataService(ref.read(apiClientProvider)),
);
