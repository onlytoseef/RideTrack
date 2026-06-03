import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridetrack/core/app_routes.dart';
import 'package:ridetrack/providers/auth_provider.dart';
import 'package:ridetrack/utils/app_spacing.dart';
import 'package:ridetrack/widgets/animated_reveal.dart';
import 'package:ridetrack/widgets/floating_shapes.dart';
import 'package:ridetrack/widgets/glass_card.dart';
import 'package:ridetrack/widgets/primary_button.dart';

class PassengerProfileScreen extends ConsumerWidget {
  const PassengerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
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
                          child: const Text('JP', style: TextStyle(color: Colors.white)),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Jamie Park',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            const Text('Premium commuter'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _ProfileTile(
                    title: 'Saved stops',
                    subtitle: 'Market Street, 4th & King',
                    icon: Icons.bookmark_outline,
                  ),
                  const SizedBox(height: 16),
                  _ProfileTile(
                    title: 'Ride history',
                    subtitle: '12 trips this month',
                    icon: Icons.timeline_outlined,
                  ),
                  const SizedBox(height: 16),
                  _ProfileTile(
                    title: 'Support',
                    subtitle: 'Need help? We are online',
                    icon: Icons.chat_bubble_outline,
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
