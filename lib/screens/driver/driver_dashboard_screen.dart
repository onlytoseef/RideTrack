import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ridetrack/dummy_data/dummy_data.dart';
import 'package:ridetrack/providers/data_provider.dart';
import 'package:ridetrack/providers/driver_trip_provider.dart';
import 'package:ridetrack/utils/app_spacing.dart';
import 'package:ridetrack/widgets/animated_reveal.dart';
import 'package:ridetrack/widgets/floating_shapes.dart';
import 'package:ridetrack/widgets/glass_card.dart';
import 'package:ridetrack/widgets/primary_button.dart';

class DriverDashboardScreen extends ConsumerStatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  ConsumerState<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends ConsumerState<DriverDashboardScreen> {
  GoogleMapController? _mapController;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<DriverTripState>(driverTripProvider, (previous, next) {
      if (_mapController == null) return;
      _mapController!.animateCamera(
        CameraUpdate.newLatLng(next.currentLocation),
      );
    });

    final trip = ref.watch(driverTripProvider);
    final route = DummyData.routes.first;
    final assignedBus = ref.watch(assignedBusProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Driver Dashboard')),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: trip.currentLocation,
                    zoom: 14.2,
                  ),
                  onMapCreated: (controller) => _mapController = controller,
                  markers: {
                    Marker(
                      markerId: const MarkerId('driver'),
                      position: trip.currentLocation,
                      rotation: trip.heading,
                      anchor: const Offset(0.5, 0.5),
                      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                    ),
                  },
                  polylines: {
                    Polyline(
                      polylineId: const PolylineId('route'),
                      color: route.color,
                      width: 5,
                      points: trip.routePath,
                    ),
                  },
                  zoomControlsEnabled: false,
                  myLocationButtonEnabled: false,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: AnimatedReveal(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assigned route',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      assignedBus.when(
                        data: (bus) {
                          return GlassCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: route.color.withOpacity(0.2),
                                      child: const Icon(Icons.directions_bus_outlined),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            bus.busNumber,
                                            style: Theme.of(context).textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Text('${bus.routeName} • ${bus.startLocation} - ${bus.endLocation}'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text('Schedule', style: Theme.of(context).textTheme.labelMedium),
                                const SizedBox(height: 6),
                                Text(bus.schedule.isEmpty ? 'Not set' : bus.schedule.join(' • ')),
                              ],
                            ),
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (error, _) => GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Text('No assigned bus yet: $error'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              label: 'Start trip',
                              onPressed: trip.isRunning
                                  ? null
                                  : () => ref.read(driverTripProvider.notifier).startTrip(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PrimaryButton(
                              label: 'Stop trip',
                              onPressed: trip.isRunning
                                  ? () => ref.read(driverTripProvider.notifier).stopTrip()
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const FloatingShapes(),
        ],
      ),
    );
  }
}
