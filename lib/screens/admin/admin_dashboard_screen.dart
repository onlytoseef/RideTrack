import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridetrack/core/app_routes.dart';
import 'package:ridetrack/models/admin_driver.dart';
import 'package:ridetrack/models/admin_stats.dart';
import 'package:ridetrack/models/bus.dart';
import 'package:ridetrack/models/bus_route.dart';
import 'package:ridetrack/providers/auth_provider.dart';
import 'package:ridetrack/providers/data_provider.dart';
import 'package:ridetrack/services/data_service.dart';
import 'package:ridetrack/utils/app_colors.dart';
import 'package:ridetrack/utils/app_spacing.dart';
import 'package:ridetrack/utils/animated_toast.dart';
import 'package:ridetrack/widgets/animated_reveal.dart';
import 'package:ridetrack/widgets/app_text_field.dart';
import 'package:ridetrack/widgets/floating_shapes.dart';
import 'package:ridetrack/widgets/glass_card.dart';
import 'package:ridetrack/widgets/primary_button.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _selectedIndex = 0;
  final _driverName = TextEditingController();
  final _driverEmail = TextEditingController();
  final _driverPassword = TextEditingController();

  final _busNumber = TextEditingController();
  final _busCapacity = TextEditingController();
  final List<DateTime> _busScheduleDates = [];

  final _routeName = TextEditingController();
  final _routeStart = TextEditingController();
  final _routeEnd = TextEditingController();

  String? _assignBusId;
  String? _assignDriverId;
  String? _assignRouteId;
  List<String> _assignSchedule = [];

  bool _isCreatingDriver = false;
  bool _isCreatingBus = false;
  bool _isCreatingRoute = false;
  bool _isAssigning = false;
  final Set<String> _busyDriverIds = {};

  @override
  void dispose() {
    _driverName.dispose();
    _driverEmail.dispose();
    _driverPassword.dispose();
    _busNumber.dispose();
    _busCapacity.dispose();
    _routeName.dispose();
    _routeStart.dispose();
    _routeEnd.dispose();
    super.dispose();
  }

  void _navigateTo(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _createDriver() async {
    if (_isCreatingDriver) return;
    if (_driverName.text.trim().isEmpty ||
        _driverEmail.text.trim().isEmpty ||
        _driverPassword.text.trim().isEmpty) {
      _toast('Driver name, email, password required', isError: true);
      return;
    }
    setState(() => _isCreatingDriver = true);
    try {
      await ref.read(dataServiceProvider).createDriver(
            name: _driverName.text.trim(),
            email: _driverEmail.text.trim(),
            password: _driverPassword.text.trim(),
          );
      ref.invalidate(adminDriversProvider);
      ref.invalidate(adminStatsProvider);
      _toast('Driver created');
      _driverName.clear();
      _driverEmail.clear();
      _driverPassword.clear();
    } catch (error) {
      _toast(error.toString().replaceAll('Exception: ', ''), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isCreatingDriver = false);
      }
    }
  }

  Future<void> _updateDriver({
    required AdminDriver driver,
    required String name,
    required String email,
    String? password,
  }) async {
    if (_busyDriverIds.contains(driver.id)) return;
    setState(() => _busyDriverIds.add(driver.id));
    try {
      await ref.read(dataServiceProvider).updateDriver(
            id: driver.id,
            name: name,
            email: email,
            password: password,
          );
      ref.invalidate(adminDriversProvider);
      _toast('Driver updated');
    } catch (error) {
      _toast(error.toString().replaceAll('Exception: ', ''), isError: true);
    } finally {
      if (mounted) {
        setState(() => _busyDriverIds.remove(driver.id));
      }
    }
  }

  Future<void> _deleteDriver(AdminDriver driver) async {
    if (_busyDriverIds.contains(driver.id)) return;
    setState(() => _busyDriverIds.add(driver.id));
    try {
      await ref.read(dataServiceProvider).deleteDriver(driver.id);
      ref.invalidate(adminDriversProvider);
      ref.invalidate(adminStatsProvider);
      _toast('Driver deleted');
    } catch (error) {
      _toast(error.toString().replaceAll('Exception: ', ''), isError: true);
    } finally {
      if (mounted) {
        setState(() => _busyDriverIds.remove(driver.id));
      }
    }
  }

  Future<void> _createBus() async {
    if (_isCreatingBus) return;
    if (_busNumber.text.trim().isEmpty) {
      _toast('Bus number required', isError: true);
      return;
    }
    final capacity = int.tryParse(_busCapacity.text.trim());
    if (capacity == null || capacity <= 0) {
      _toast('Total seats must be a valid number', isError: true);
      return;
    }
    if (_busScheduleDates.isEmpty) {
      _toast('Please add at least one schedule time', isError: true);
      return;
    }
    setState(() => _isCreatingBus = true);
    try {
      await ref.read(dataServiceProvider).createBus(
            busNumber: _busNumber.text.trim(),
            schedule: _busScheduleDates.map((item) => item.toIso8601String()).toList(),
            capacity: capacity,
          );
      ref.invalidate(busesProvider);
      ref.invalidate(adminStatsProvider);
      _toast('Bus created');
      _busNumber.clear();
      _busCapacity.clear();
      _busScheduleDates.clear();
    } catch (error) {
      _toast(error.toString().replaceAll('Exception: ', ''), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isCreatingBus = false);
      }
    }
  }

  Future<void> _createRoute() async {
    if (_isCreatingRoute) return;
    if (_routeName.text.trim().isEmpty ||
        _routeStart.text.trim().isEmpty ||
        _routeEnd.text.trim().isEmpty) {
      _toast('Route name, start, end required', isError: true);
      return;
    }
    setState(() => _isCreatingRoute = true);
    try {
      await ref.read(dataServiceProvider).createRoute(
            routeName: _routeName.text.trim(),
            startLocation: _routeStart.text.trim(),
            endLocation: _routeEnd.text.trim(),
          );
      ref.invalidate(routesProvider);
      ref.invalidate(adminStatsProvider);
      _toast('Route created');
    } catch (error) {
      _toast(error.toString().replaceAll('Exception: ', ''), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isCreatingRoute = false);
      }
    }
  }

  Future<void> _assignDriver() async {
    if (_isAssigning) return;
    if (_assignBusId == null || _assignDriverId == null || _assignRouteId == null) {
      _toast('Select bus, driver, and route', isError: true);
      return;
    }
    setState(() => _isAssigning = true);
    try {
      await ref.read(dataServiceProvider).assignDriver(
            busId: _assignBusId!,
            driverId: _assignDriverId!,
            routeId: _assignRouteId!,
            schedule: _assignSchedule,
          );
      ref.invalidate(busesProvider);
      ref.invalidate(assignedBusProvider);
      _toast('Assignment updated');
    } catch (error) {
      _toast(error.toString().replaceAll('Exception: ', ''), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isAssigning = false);
      }
    }
  }

  void _selectAssignBus(String? busId, List<Bus> buses) {
    setState(() {
      _assignBusId = busId;
      final match = buses.where((bus) => bus.id == busId).toList();
      _assignSchedule = match.isEmpty ? [] : match.first.schedule;
    });
  }

  void _selectAssignDriver(String? driverId) {
    setState(() => _assignDriverId = driverId);
  }

  void _selectAssignRoute(String? routeId) {
    setState(() => _assignRouteId = routeId);
  }

  Future<void> _addBusScheduleDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null) return;
    final selected = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() => _busScheduleDates.add(selected));
  }

  void _removeBusScheduleDate(DateTime value) {
    setState(() => _busScheduleDates.remove(value));
  }

  void _toast(String message, {bool isError = false}) {
    AnimatedToast.show(context, message: message, isError: isError);
  }

  @override
  Widget build(BuildContext context) {
    final routes = ref.watch(routesProvider);
    final buses = ref.watch(busesProvider);
    final stats = ref.watch(adminStatsProvider);
    final drivers = ref.watch(adminDriversProvider);
    final isWide = MediaQuery.of(context).size.width >= 900;

    final content = switch (_selectedIndex) {
      0 => _OverviewPage(stats: stats, buses: buses),
      1 => _DriversPage(
          nameController: _driverName,
          emailController: _driverEmail,
          passwordController: _driverPassword,
          drivers: drivers,
          isLoading: _isCreatingDriver,
          onCreate: _createDriver,
          onEdit: _updateDriver,
          onDelete: _deleteDriver,
          busyDriverIds: _busyDriverIds,
          onBack: () => _navigateTo(0),
        ),
      2 => _BusesPage(
          busNumberController: _busNumber,
          capacityController: _busCapacity,
          scheduleDates: _busScheduleDates,
          onAddSchedule: _addBusScheduleDate,
          onRemoveSchedule: _removeBusScheduleDate,
          buses: buses,
          isLoading: _isCreatingBus,
          onCreate: _createBus,
          onBack: () => _navigateTo(0),
        ),
      3 => _RoutesPage(
          routeNameController: _routeName,
          startController: _routeStart,
          endController: _routeEnd,
          routes: routes,
          isLoading: _isCreatingRoute,
          onCreate: _createRoute,
          onBack: () => _navigateTo(0),
        ),
      _ => _AssignPage(
          drivers: drivers,
          buses: buses,
          routes: routes,
          selectedBusId: _assignBusId,
          selectedDriverId: _assignDriverId,
          selectedRouteId: _assignRouteId,
          schedule: _assignSchedule,
          onBusChanged: _selectAssignBus,
          onDriverChanged: _selectAssignDriver,
          onRouteChanged: _selectAssignRoute,
          isLoading: _isAssigning,
          onAssign: _assignDriver,
          onBack: () => _navigateTo(0),
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (route) => false,
              );
            },
          ),
        ],
      ),
      drawer: isWide
          ? null
          : Drawer(
              child: SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text('Manage', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    _NavTile(
                      label: 'Overview',
                      icon: Icons.dashboard_outlined,
                      isSelected: _selectedIndex == 0,
                      onTap: () {
                        Navigator.pop(context);
                        _navigateTo(0);
                      },
                    ),
                    _NavTile(
                      label: 'Drivers',
                      icon: Icons.badge_outlined,
                      isSelected: _selectedIndex == 1,
                      onTap: () {
                        Navigator.pop(context);
                        _navigateTo(1);
                      },
                    ),
                    _NavTile(
                      label: 'Buses',
                      icon: Icons.directions_bus_outlined,
                      isSelected: _selectedIndex == 2,
                      onTap: () {
                        Navigator.pop(context);
                        _navigateTo(2);
                      },
                    ),
                    _NavTile(
                      label: 'Routes',
                      icon: Icons.route_outlined,
                      isSelected: _selectedIndex == 3,
                      onTap: () {
                        Navigator.pop(context);
                        _navigateTo(3);
                      },
                    ),
                    _NavTile(
                      label: 'Assign Bus',
                      icon: Icons.swap_horiz_outlined,
                      isSelected: _selectedIndex == 4,
                      onTap: () {
                        Navigator.pop(context);
                        _navigateTo(4);
                      },
                    ),
                  ],
                ),
              ),
            ),
      body: Stack(
        children: [
          const FloatingShapes(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                if (isWide)
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _navigateTo,
                    backgroundColor: Colors.transparent,
                    labelType: NavigationRailLabelType.all,
                    leading: const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: CircleAvatar(child: Icon(Icons.admin_panel_settings_outlined)),
                    ),
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.dashboard_outlined),
                        label: Text('Overview'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.badge_outlined),
                        label: Text('Drivers'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.directions_bus_outlined),
                        label: Text('Buses'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.route_outlined),
                        label: Text('Routes'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.swap_horiz_outlined),
                        label: Text('Assign Bus'),
                      ),
                    ],
                  ),
                Expanded(
                  child: AnimatedReveal(
                    child: ListView(
                      children: [
                        _HeaderCard(),
                        const SizedBox(height: 16),
                        content,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewPage extends StatelessWidget {
  const _OverviewPage({required this.stats, required this.buses});

  final AsyncValue<AdminStats> stats;
  final AsyncValue<List<Bus>> buses;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StatsSection(stats: stats, buses: buses),
      ],
    );
  }
}

class _DriversPage extends StatelessWidget {
  const _DriversPage({
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.drivers,
    required this.isLoading,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
    required this.busyDriverIds,
    required this.onBack,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final AsyncValue<List<AdminDriver>> drivers;
  final bool isLoading;
  final VoidCallback onCreate;
  final Future<void> Function({
    required AdminDriver driver,
    required String name,
    required String email,
    String? password,
  }) onEdit;
  final Future<void> Function(AdminDriver driver) onDelete;
  final Set<String> busyDriverIds;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Back to overview',
            ),
            const SizedBox(width: 4),
            Text('Create driver', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(label: 'Driver name', hint: 'Ava Chen', controller: nameController),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Driver email',
                hint: 'driver@ridetrack.com',
                keyboardType: TextInputType.emailAddress,
                controller: emailController,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Password',
                hint: '********',
                obscureText: true,
                controller: passwordController,
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: isLoading ? 'Creating...' : 'Create driver',
                isLoading: isLoading,
                onPressed: isLoading ? null : onCreate,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Drivers', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        drivers.when(
          data: (items) => SizedBox(
            height: 360,
            child: Scrollbar(
              thumbVisibility: true,
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final driver = items[index];
                  return GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                          child: const Icon(Icons.badge_outlined),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(driver.name,
                                  style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text(driver.email),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: busyDriverIds.contains(driver.id)
                              ? null
                              : () => _showEditDialog(context, driver),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          onPressed: busyDriverIds.contains(driver.id)
                              ? null
                              : () => _confirmDelete(context, driver),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Failed to load drivers: $error'),
        ),
      ],
    );
  }

  Future<void> _showEditDialog(BuildContext context, AdminDriver driver) async {
    final nameController = TextEditingController(text: driver.name);
    final emailController = TextEditingController(text: driver.email);
    final passwordController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit driver'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                label: 'Name',
                hint: 'Driver name',
                controller: nameController,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Email',
                hint: 'driver@ridetrack.com',
                keyboardType: TextInputType.emailAddress,
                controller: emailController,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'New password (optional)',
                hint: '********',
                obscureText: true,
                controller: passwordController,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              label: 'Save',
              isExpanded: false,
              onPressed: () async {
                final name = nameController.text.trim();
                final email = emailController.text.trim();
                final password = passwordController.text.trim();
                Navigator.pop(context);
                await onEdit(
                  driver: driver,
                  name: name,
                  email: email,
                  password: password.isEmpty ? null : password,
                );
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, AdminDriver driver) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete driver'),
          content: Text('Remove ${driver.name}? This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              label: 'Delete',
              isExpanded: false,
              onPressed: () async {
                Navigator.pop(context);
                await onDelete(driver);
              },
            ),
          ],
        );
      },
    );
  }
}

class _BusesPage extends StatelessWidget {
  const _BusesPage({
    required this.busNumberController,
    required this.capacityController,
    required this.scheduleDates,
    required this.onAddSchedule,
    required this.onRemoveSchedule,
    required this.buses,
    required this.isLoading,
    required this.onCreate,
    required this.onBack,
  });

  final TextEditingController busNumberController;
  final TextEditingController capacityController;
  final List<DateTime> scheduleDates;
  final VoidCallback onAddSchedule;
  final ValueChanged<DateTime> onRemoveSchedule;
  final AsyncValue<List<Bus>> buses;
  final bool isLoading;
  final VoidCallback onCreate;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Back to overview',
            ),
            const SizedBox(width: 4),
            Text('Create bus', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'Bus number',
                hint: 'RT-21A',
                controller: busNumberController,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Total seats',
                hint: '40',
                keyboardType: TextInputType.number,
                controller: capacityController,
              ),
              const SizedBox(height: 12),
              Text('Schedule', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in scheduleDates)
                    Chip(
                      label: Text(
                        '${item.day}/${item.month} ${item.hour.toString().padLeft(2, '0')}:${item.minute.toString().padLeft(2, '0')}',
                      ),
                      onDeleted: () => onRemoveSchedule(item),
                    ),
                  ActionChip(
                    onPressed: onAddSchedule,
                    label: const Text('Add date & time'),
                    avatar: const Icon(Icons.add, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: isLoading ? 'Creating...' : 'Create bus',
                isLoading: isLoading,
                onPressed: isLoading ? null : onCreate,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Current buses', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        buses.when(
          data: (items) => Column(
            children: items
                .map(
                  (bus) => GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('${bus.name} • ${bus.id}'),
                        ),
                        Text(bus.status),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Failed to load buses: $error'),
        ),
      ],
    );
  }
}

class _RoutesPage extends StatelessWidget {
  const _RoutesPage({
    required this.routeNameController,
    required this.startController,
    required this.endController,
    required this.routes,
    required this.isLoading,
    required this.onCreate,
    required this.onBack,
  });

  final TextEditingController routeNameController;
  final TextEditingController startController;
  final TextEditingController endController;
  final AsyncValue<List<BusRoute>> routes;
  final bool isLoading;
  final VoidCallback onCreate;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Back to overview',
            ),
            const SizedBox(width: 4),
            Text('Create route', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'Route name',
                hint: 'Market Express',
                controller: routeNameController,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Departure',
                hint: 'Civic Center',
                controller: startController,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Destination',
                hint: 'Mission Bay',
                controller: endController,
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: isLoading ? 'Creating...' : 'Create route',
                isLoading: isLoading,
                onPressed: isLoading ? null : onCreate,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Current routes', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        routes.when(
          data: (items) => Column(
            children: items
                .map(
                  (route) => GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Text('${route.name} • ${route.id}'),
                  ),
                )
                .toList(),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Failed to load routes: $error'),
        ),
      ],
    );
  }
}

class _AssignPage extends StatelessWidget {
  const _AssignPage({
    required this.drivers,
    required this.buses,
    required this.routes,
    required this.selectedBusId,
    required this.selectedDriverId,
    required this.selectedRouteId,
    required this.schedule,
    required this.onBusChanged,
    required this.onDriverChanged,
    required this.onRouteChanged,
    required this.isLoading,
    required this.onAssign,
    required this.onBack,
  });

  final AsyncValue<List<AdminDriver>> drivers;
  final AsyncValue<List<Bus>> buses;
  final AsyncValue<List<BusRoute>> routes;
  final String? selectedBusId;
  final String? selectedDriverId;
  final String? selectedRouteId;
  final List<String> schedule;
  final void Function(String?, List<Bus>) onBusChanged;
  final ValueChanged<String?> onDriverChanged;
  final ValueChanged<String?> onRouteChanged;
  final bool isLoading;
  final VoidCallback onAssign;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Back to overview',
            ),
            const SizedBox(width: 4),
            Text('Assign bus to driver', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buses.when(
                data: (items) => DropdownButtonFormField<String>(
                  value: selectedBusId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Bus'),
                  items: items
                      .map(
                        (bus) => DropdownMenuItem(
                          value: bus.id,
                          child: Text(
                            '${bus.name} • ${_shortId(bus.id)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => onBusChanged(value, items),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (error, _) => Text('Failed to load buses: $error'),
              ),
              const SizedBox(height: 12),
              drivers.when(
                data: (items) => DropdownButtonFormField<String>(
                  value: selectedDriverId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Driver'),
                  items: items
                      .map(
                        (driver) => DropdownMenuItem(
                          value: driver.id,
                          child: Text(
                            '${driver.name} • ${driver.email}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: onDriverChanged,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (error, _) => Text('Failed to load drivers: $error'),
              ),
              const SizedBox(height: 12),
              routes.when(
                data: (items) => DropdownButtonFormField<String>(
                  value: selectedRouteId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Route'),
                  items: items
                      .map(
                        (route) => DropdownMenuItem(
                          value: route.id,
                          child: Text(
                            '${route.name} • ${route.from} - ${route.to}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: onRouteChanged,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (error, _) => Text('Failed to load routes: $error'),
              ),
              const SizedBox(height: 12),
              Text('Schedule (auto-filled)', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              schedule.isEmpty
                  ? const Text('Select a bus to see its schedule.')
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: schedule
                          .map(
                            (entry) => Chip(
                              label: Text(_formatSchedule(entry)),
                            ),
                          )
                          .toList(),
                    ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: isLoading ? 'Assigning...' : 'Assign now',
                isLoading: isLoading,
                onPressed: isLoading ? null : onAssign,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Assigned buses', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        buses.when(
          data: (items) {
            final assigned = items
                .where((bus) => bus.driverName.isNotEmpty && bus.driverName != 'Unassigned')
                .toList();
            if (assigned.isEmpty) {
              return const Text('No assigned buses yet.');
            }
            return Column(
              children: assigned
                  .map(
                    (bus) => GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.directions_bus_outlined),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  bus.name,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              Text(bus.status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Driver: ${bus.driverName}'),
                          const SizedBox(height: 4),
                          Text('Route: ${_routeName(bus.routeId)}'),
                          const SizedBox(height: 8),
                          bus.schedule.isEmpty
                              ? const Text('Schedule: not set')
                              : Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: bus.schedule
                                      .map(
                                        (entry) => Chip(
                                          label: Text(_formatSchedule(entry)),
                                        ),
                                      )
                                      .toList(),
                                ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Failed to load buses: $error'),
        ),
      ],
    );
  }

  static String _shortId(String value) {
    if (value.length <= 6) return value;
    return value.substring(value.length - 6);
  }

  static String _formatSchedule(String value) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;
    final day = parsed.day.toString().padLeft(2, '0');
    final month = parsed.month.toString().padLeft(2, '0');
    final hour = parsed.hour.toString().padLeft(2, '0');
    final minute = parsed.minute.toString().padLeft(2, '0');
    return '$day/$month $hour:$minute';
  }

  String _routeName(String id) {
    return routes.maybeWhen(
      data: (items) => items.firstWhere(
        (route) => route.id == id,
        orElse: () => BusRoute(
          id: id,
          name: 'Route',
          from: '- ',
          to: '- ',
          stops: 0,
          durationMinutes: 0,
          color: Colors.transparent,
        ),
      ).name,
      orElse: () => 'Route',
    );
  }
}

class _StatsSection extends StatelessWidget {
  const _StatsSection({required this.stats, required this.buses});

  final AsyncValue<AdminStats> stats;
  final AsyncValue<List<Bus>> buses;

  int _activeBuses(List<Bus> items) {
    return items.where((bus) => bus.status.toLowerCase() == 'active').length;
  }

  @override
  Widget build(BuildContext context) {
    return stats.when(
      data: (value) {
        final activeCount = buses.maybeWhen(
          data: (items) => _activeBuses(items),
          orElse: () => 0,
        );
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _StatCard(
              title: 'Total drivers',
              value: value.totalDrivers.toString(),
              icon: Icons.badge_outlined,
              gradient: const [Color(0xFF4C7BFF), Color(0xFF66D5FF)],
              accent: const Color(0xFF1C3FAA),
            ),
            _StatCard(
              title: 'Total buses',
              value: value.totalBuses.toString(),
              icon: Icons.directions_bus_outlined,
              gradient: const [Color(0xFF1DBA8A), Color(0xFF6CE6C0)],
              accent: const Color(0xFF0D7D5B),
            ),
            _StatCard(
              title: 'Total routes',
              value: value.totalRoutes.toString(),
              icon: Icons.route_outlined,
              gradient: const [Color(0xFFFF8C5C), Color(0xFFFFC07A)],
              accent: const Color(0xFFB8572A),
            ),
            _StatCard(
              title: 'Active buses',
              value: activeCount.toString(),
              icon: Icons.bolt_outlined,
              gradient: const [Color(0xFF7B5CFF), Color(0xFFC98BFF)],
              accent: const Color(0xFF4C2AAF),
            ),
          ],
        );
      },
      loading: () => Wrap(
        spacing: 16,
        runSpacing: 16,
        children: const [
          _StatSkeleton(),
          _StatSkeleton(),
          _StatSkeleton(),
        ],
      ),
      error: (error, _) => GlassCard(
        padding: const EdgeInsets.all(16),
        child: Text('Failed to load stats: $error'),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
    required this.accent,
  });

  final String title;
  final String value;
  final IconData icon;
  final List<Color> gradient;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final cardWidth = width >= 900 ? (width - 220) / 2.4 : double.infinity;
    return Container(
      width: cardWidth,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 18,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Live',
              style: TextStyle(color: accent, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatSkeleton extends StatelessWidget {
  const _StatSkeleton();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final cardWidth = width >= 900 ? (width - 220) / 2.4 : double.infinity;
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: SizedBox(
        width: cardWidth,
        height: 92,
        child: Row(
          children: [
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(height: 12, width: 120, color: Colors.white24),
                  const SizedBox(height: 10),
                  Container(height: 20, width: 60, color: Colors.white38),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: isSelected ? colors.primary : null),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? colors.primary : null,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selected: isSelected,
      selectedTileColor: colors.primary.withOpacity(0.12),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: AppColors.brandPrimary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.analytics_outlined, color: AppColors.brandPrimary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('City operations', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('Admin flow: driver → bus → route → assign',
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.brandSecondary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text('Online', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
