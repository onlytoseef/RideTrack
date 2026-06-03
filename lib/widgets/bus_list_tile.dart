import 'package:flutter/material.dart';
import 'package:ridetrack/models/bus.dart';
import 'package:ridetrack/models/bus_route.dart';

class BusListTile extends StatelessWidget {
  final Bus bus;
  final BusRoute route;
  final VoidCallback? onTap;

  const BusListTile({
    super.key,
    required this.bus,
    required this.route,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: route.color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: route.color.withOpacity(0.15),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: route.color,
          child: Text(
            bus.name.substring(0, 1),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(bus.name),
        subtitle: Text('${route.name} • ${bus.status}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_alt_rounded, size: 18),
            const SizedBox(height: 4),
            Text('${bus.occupancy}'),
          ],
        ),
      ),
    );
  }
}
