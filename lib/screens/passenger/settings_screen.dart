import 'package:flutter/material.dart';
import 'package:ridetrack/utils/app_spacing.dart';
import 'package:ridetrack/widgets/animated_reveal.dart';
import 'package:ridetrack/widgets/floating_shapes.dart';
import 'package:ridetrack/widgets/glass_card.dart';

class PassengerSettingsScreen extends StatelessWidget {
  const PassengerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Stack(
        children: [
          const FloatingShapes(),
          AnimatedReveal(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: const [
                _SettingsTile(
                  title: 'Live alerts',
                  subtitle: 'Vibrate when the bus is close',
                  icon: Icons.notifications_active_outlined,
                ),
                SizedBox(height: 12),
                _SettingsTile(
                  title: 'Dark mode',
                  subtitle: 'Follows your system settings',
                  icon: Icons.dark_mode_outlined,
                ),
                SizedBox(height: 12),
                _SettingsTile(
                  title: 'City region',
                  subtitle: 'San Francisco, CA',
                  icon: Icons.public_outlined,
                ),
                SizedBox(height: 12),
                _SettingsTile(
                  title: 'Payments',
                  subtitle: 'Not available in MVP',
                  icon: Icons.credit_card_outlined,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SettingsTile({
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
