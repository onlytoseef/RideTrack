import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridetrack/models/assigned_bus.dart';
import 'package:ridetrack/models/admin_driver.dart';
import 'package:ridetrack/models/admin_stats.dart';
import 'package:ridetrack/models/bus.dart';
import 'package:ridetrack/models/bus_route.dart';
import 'package:ridetrack/models/dashboard_summary.dart';
import 'package:ridetrack/services/data_service.dart';

final routesProvider = FutureProvider<List<BusRoute>>(
  (ref) => ref.read(dataServiceProvider).fetchRoutes(),
);

final busesProvider = FutureProvider<List<Bus>>(
  (ref) => ref.read(dataServiceProvider).fetchBuses(),
);

final dashboardProvider = FutureProvider<DashboardSummary>(
  (ref) => ref.read(dataServiceProvider).fetchDashboard(),
);

final assignedBusProvider = FutureProvider<AssignedBus>(
  (ref) => ref.read(dataServiceProvider).fetchAssignedBus(),
);

final adminStatsProvider = FutureProvider<AdminStats>(
  (ref) => ref.read(dataServiceProvider).fetchAdminStats(),
);

final adminDriversProvider = FutureProvider<List<AdminDriver>>(
  (ref) => ref.read(dataServiceProvider).fetchDrivers(),
);
