import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ridetrack/dummy_data/dummy_data.dart';
import 'package:ridetrack/providers/data_provider.dart';
import 'package:ridetrack/providers/tracking_provider.dart';
import 'package:ridetrack/utils/app_colors.dart';
import 'package:ridetrack/utils/app_spacing.dart';
import 'package:ridetrack/widgets/animated_reveal.dart';
import 'package:ridetrack/widgets/bus_details_sheet.dart';
import 'package:ridetrack/widgets/bus_list_tile.dart';
import 'package:ridetrack/widgets/eta_card.dart';
import 'package:ridetrack/widgets/floating_shapes.dart';
import 'package:ridetrack/widgets/glass_card.dart';
import 'package:ridetrack/widgets/route_card.dart';
import 'package:ridetrack/widgets/section_header.dart';

class PassengerHomeScreen extends ConsumerStatefulWidget {
  const PassengerHomeScreen({super.key});

  @override
  ConsumerState<PassengerHomeScreen> createState() => _PassengerHomeScreenState();
}

class _PassengerHomeScreenState extends ConsumerState<PassengerHomeScreen> {
  GoogleMapController? _mapController;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TrackingState>(trackingProvider, (previous, next) {
      if (_mapController == null) return;
      _mapController!.animateCamera(
        CameraUpdate.newLatLng(next.busPosition),
      );
    });

    final tracking = ref.watch(trackingProvider);
    final routesAsync = ref.watch(routesProvider);
    final busesAsync = ref.watch(busesProvider);
    final route = routesAsync.maybeWhen(
      data: (routes) => routes.isNotEmpty ? routes.first : DummyData.routes.first,
      orElse: () => DummyData.routes.first,
    );

    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('bus'),
        position: tracking.busPosition,
        rotation: tracking.heading,
        anchor: const Offset(0.5, 0.5),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
      Marker(
        markerId: const MarkerId('user'),
        position: tracking.userPosition,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ),
    };

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: tracking.busPosition,
              zoom: 14.4,
            ),
            onMapCreated: (controller) => _mapController = controller,
            markers: markers,
            polylines: {
              Polyline(
                polylineId: const PolylineId('route'),
                color: route.color,
                width: 5,
                points: tracking.routePath,
              ),
            },
            zoomControlsEnabled: false,
            myLocationButtonEnabled: false,
          ),
          const FloatingShapes(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AnimatedReveal(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: route.color.withOpacity(0.2),
                            child: const Icon(Icons.directions_bus_rounded),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Morning commute',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text('Tracking ${route.name}'),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.wifi_tethering_rounded,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.38,
            minChildSize: 0.24,
            maxChildSize: 0.78,
            builder: (context, controller) {
              return Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.92),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 22,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: ListView(
                  controller: controller,
                  children: [
                    Center(
                      child: Container(
                        width: 48,
                        height: 5,
                        decoration: BoxDecoration(
                          color: AppColors.brandPrimary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const SectionHeader(title: 'Routes'),
                    const SizedBox(height: 12),
                    routesAsync.when(
                      data: (routes) {
                        final items = routes.isNotEmpty ? routes : DummyData.routes;
                        return SizedBox(
                          height: 150,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: items.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return AnimatedReveal(
                                delay: Duration(milliseconds: 120 + (index * 80)),
                                offset: const Offset(0.2, 0),
                                child: RouteCard(route: item, isSelected: index == 0),
                              );
                            },
                          ),
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Text('Failed to load routes: $error'),
                    ),
                    const SizedBox(height: 20),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 220),
                      child: EtaCard(label: tracking.etaLabel, minutes: tracking.etaMinutes),
                    ),
                    const SizedBox(height: 20),
                    const SectionHeader(title: 'Nearby buses'),
                    const SizedBox(height: 12),
                    busesAsync.when(
                      data: (buses) {
                        final items = buses.isNotEmpty ? buses : DummyData.buses;
                        return Column(
                          children: items.asMap().entries.map((entry) {
                            final index = entry.key;
                            final bus = entry.value;
                            final busRoute = routesAsync.maybeWhen(
                                  data: (routes) => routes.firstWhere(
                                    (route) => route.id == bus.routeId,
                                    orElse: () => DummyData.routes.first,
                                  ),
                                  orElse: () => DummyData.routes.first,
                                );
                            return AnimatedReveal(
                              delay: Duration(milliseconds: 260 + (index * 80)),
                              child: BusListTile(
                                bus: bus,
                                route: busRoute,
                                onTap: () => BusDetailsSheet.show(context, bus, busRoute),
                              ),
                            );
                          }).toList(),
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Text('Failed to load buses: $error'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
