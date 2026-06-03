import 'package:flutter/material.dart';
import 'package:ridetrack/models/bus.dart';
import 'package:ridetrack/models/bus_route.dart';
import 'package:ridetrack/utils/app_spacing.dart';
import 'package:ridetrack/widgets/glass_card.dart';
import 'package:ridetrack/widgets/primary_button.dart';

class BusDetailsSheet extends StatelessWidget {
  final Bus bus;
  final BusRoute route;

  const BusDetailsSheet({
    super.key,
    required this.bus,
    required this.route,
  });

  static Future<void> show(BuildContext context, Bus bus, BusRoute route) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => BusDetailsSheet(bus: bus, route: route),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: GlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 5,
                width: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              bus.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('${route.from} - ${route.to}'),
            const SizedBox(height: 16),
            Row(
              children: [
                _InfoChip(label: bus.status, icon: Icons.bolt_rounded),
                const SizedBox(width: 12),
                _InfoChip(
                  label: '${bus.occupancy} riders',
                  icon: Icons.people_alt_rounded,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Driver',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: route.color.withOpacity(0.2),
                  child: const Icon(Icons.person, color: Colors.black54),
                ),
                const SizedBox(width: 12),
                Text(bus.driverName),
              ],
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Track This Bus', onPressed: () {}),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _InfoChip({
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}
