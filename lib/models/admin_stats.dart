class AdminStats {
  final int totalDrivers;
  final int totalBuses;
  final int totalRoutes;

  const AdminStats({
    required this.totalDrivers,
    required this.totalBuses,
    required this.totalRoutes,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      totalDrivers: (json['totalDrivers'] as num?)?.toInt() ?? 0,
      totalBuses: (json['totalBuses'] as num?)?.toInt() ?? 0,
      totalRoutes: (json['totalRoutes'] as num?)?.toInt() ?? 0,
    );
  }
}
