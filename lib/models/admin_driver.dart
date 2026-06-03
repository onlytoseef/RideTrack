class AdminDriver {
  final String id;
  final String name;
  final String email;

  const AdminDriver({
    required this.id,
    required this.name,
    required this.email,
  });

  factory AdminDriver.fromJson(Map<String, dynamic> json) {
    return AdminDriver(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Driver',
      email: json['email']?.toString() ?? '',
    );
  }
}
