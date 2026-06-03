class DashboardSummary {
  final int activeBuses;
  final int activeRoutes;
  final double averageEtaMinutes;
  final int alerts;

  const DashboardSummary({
    required this.activeBuses,
    required this.activeRoutes,
    required this.averageEtaMinutes,
    required this.alerts,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      activeBuses: (json['activeBuses'] as num?)?.toInt() ?? 0,
      activeRoutes: (json['activeRoutes'] as num?)?.toInt() ?? 0,
      averageEtaMinutes: (json['averageEtaMinutes'] as num?)?.toDouble() ?? 0,
      alerts: (json['alerts'] as num?)?.toInt() ?? 0,
    );
  }
}
