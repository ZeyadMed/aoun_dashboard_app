import 'package:equatable/equatable.dart';

/// رد `GET /api/dashboard/auth/me/permissions`.
class MyPermissions extends Equatable {
  final String userId;
  final String userName;
  final String email;
  final String role;
  final List<String> permissions;

  const MyPermissions({
    this.userId = '',
    this.userName = '',
    this.email = '',
    this.role = '',
    this.permissions = const [],
  });

  factory MyPermissions.fromJson(Map<String, dynamic> json) {
    final raw = json['permissions'];
    return MyPermissions(
      userId: json['userId']?.toString() ?? '',
      userName: json['userName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      permissions: raw is List
          ? raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
          : const [],
    );
  }

  @override
  List<Object?> get props => [userId, userName, email, role, permissions];
}
