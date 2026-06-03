class AssignedBus {
  final String id;
  final String busNumber;
  final String routeName;
  final String startLocation;
  final String endLocation;
  final List<String> schedule;

  const AssignedBus({
    required this.id,
    required this.busNumber,
    required this.routeName,
    required this.startLocation,
    required this.endLocation,
    required this.schedule,
  });

  factory AssignedBus.fromJson(Map<String, dynamic> json) {
    final route = json['currentRoute'] as Map<String, dynamic>?;
    final schedule = (json['schedule'] as List<dynamic>?) ?? [];
    return AssignedBus(
      id: json['_id']?.toString() ?? '',
      busNumber: json['busNumber']?.toString() ?? '-',
      routeName: route?['routeName']?.toString() ?? '-',
      startLocation: route?['startLocation']?.toString() ?? '-',
      endLocation: route?['endLocation']?.toString() ?? '-',
      schedule: schedule.map((e) => e.toString()).toList(),
    );
  }
}
