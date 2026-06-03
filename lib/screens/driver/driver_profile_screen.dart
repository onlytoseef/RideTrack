import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridetrack/core/app_routes.dart';
import 'package:ridetrack/providers/auth_provider.dart';
import 'package:ridetrack/dummy_data/dummy_data.dart';
import 'package:ridetrack/utils/app_spacing.dart';
import 'package:ridetrack/widgets/animated_reveal.dart';
import 'package:ridetrack/widgets/floating_shapes.dart';
import 'package:ridetrack/widgets/glass_card.dart';
import 'package:ridetrack/widgets/primary_button.dart';

class DriverProfileScreen extends ConsumerWidget {
  const DriverProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driver = DummyData.drivers.first;
    return Scaffold(
      appBar: AppBar(title: const Text('Driver Profile')),
      body: Stack(
        children: [
          const FloatingShapes(),
          Padding(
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
                          radius: 30,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: Text(
                            driver.name.substring(0, 2).toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(driver.name, style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 4),
                            Text('Rating ${driver.rating.toStringAsFixed(1)}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _ProfileTile(
                    title: 'Shift status',
                    subtitle: 'Online and ready',
                    icon: Icons.check_circle_outline,
                  ),
                  const SizedBox(height: 16),
                  _ProfileTile(
                    title: 'Vehicle',
                    subtitle: 'RideTrack One',
                    icon: Icons.directions_bus_outlined,
                  ),
                  const SizedBox(height: 16),
                  _ProfileTile(
                    title: 'Trips completed',
                    subtitle: '42 this week',
                    icon: Icons.flag_outlined,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Log out',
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
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _ProfileTile({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
            child: Icon(icon, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(subtitle),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
