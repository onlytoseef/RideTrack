class Bus {
  final String id;
  final String name;
  final String routeId;
  final String driverName;
  final int occupancy;
  final String status;
  final int capacity;
  final List<String> schedule;

  const Bus({
    required this.id,
    required this.name,
    required this.routeId,
    required this.driverName,
    required this.occupancy,
    required this.status,
    required this.capacity,
    required this.schedule,
  });
}
