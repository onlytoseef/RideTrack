class ApiUser {
  final String id;
  final String name;
  final String email;
  final String role;

  const ApiUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory ApiUser.fromJson(Map<String, dynamic> json) {
    return ApiUser(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'passenger',
    );
  }
}
