import 'package:flutter/material.dart';
import 'package:ridetrack/models/bus_route.dart';

class RouteCard extends StatelessWidget {
  final BusRoute route;
  final bool isSelected;

  const RouteCard({
    super.key,
    required this.route,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = route.color;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.18) : Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(isSelected ? 0.25 : 0.12),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              route.name,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${route.from} - ${route.to}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text('${route.stops} stops • ${route.durationMinutes} min'),
        ],
      ),
    );
  }
}
