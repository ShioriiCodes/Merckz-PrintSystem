import 'package:cloud_firestore/cloud_firestore.dart';

enum AuthUserRole {
  admin,
  manager,
  staff,
}

class AuthUserProfile {
  const AuthUserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.branchId,
    required this.isActive,
    required this.createdAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final AuthUserRole role;
  final String branchId;
  final bool isActive;
  final Timestamp createdAt;

  bool get isAdmin => role == AuthUserRole.admin;

  String get roleLabel => switch (role) {
        AuthUserRole.admin => 'Admin',
        AuthUserRole.manager => 'Manager',
        AuthUserRole.staff => 'Staff',
      };

  static AuthUserRole _parseRole(String raw) {
    return switch (raw) {
      'admin' => AuthUserRole.admin,
      'manager' => AuthUserRole.manager,
      'staff' => AuthUserRole.staff,
      _ => throw FormatException('Unknown role: $raw'),
    };
  }

  factory AuthUserProfile.fromDoc({
    required String uid,
    required DocumentSnapshot<Map<String, dynamic>> doc,
  }) {
    final data = doc.data();
    if (data == null) {
      throw StateError('User doc has no data.');
    }

    final roleRaw = (data['role'] as String?) ?? '';
    final createdAt = data['createdAt'];
    if (createdAt is! Timestamp) {
      throw FormatException('createdAt must be a Firestore Timestamp.');
    }

    return AuthUserProfile(
      uid: uid,
      fullName: (data['fullName'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      role: _parseRole(roleRaw),
      branchId: (data['branchId'] as String?) ?? '',
      isActive: (data['isActive'] as bool?) ?? false,
      createdAt: createdAt,
    );
  }
}

