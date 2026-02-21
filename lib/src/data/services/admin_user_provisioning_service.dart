import 'package:cloud_functions/cloud_functions.dart';

class CreateUserRequest {
  const CreateUserRequest({
    required this.fullName,
    required this.email,
    required this.role,
    required this.branchId,
    required this.isActive,
    this.tempPassword,
  });

  final String fullName;
  final String email;
  final String role; // "manager" | "staff"
  final String branchId;
  final bool isActive;
  final String? tempPassword;

  Map<String, Object?> toJson() => <String, Object?>{
        'fullName': fullName,
        'email': email,
        'role': role,
        'branchId': branchId,
        'isActive': isActive,
        if (tempPassword != null && tempPassword!.trim().isNotEmpty)
          'tempPassword': tempPassword,
      };
}

class CreateUserResult {
  const CreateUserResult({
    required this.uid,
    this.tempPassword,
  });

  final String uid;
  final String? tempPassword; // Only returned if generated server-side (or if you choose to return it)

  factory CreateUserResult.fromJson(Map<String, dynamic> json) {
    final uid = (json['uid'] as String?) ?? '';
    if (uid.trim().isEmpty) {
      throw const FormatException('Invalid response from server (missing uid).');
    }
    return CreateUserResult(
      uid: uid,
      tempPassword: json['tempPassword'] as String?,
    );
  }
}

class AdminUserProvisioningService {
  AdminUserProvisioningService({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;

  Future<CreateUserResult> createUser(CreateUserRequest request) async {
    final callable = _functions.httpsCallable('createUser');
    try {
      final res = await callable.call<Map<String, dynamic>>(request.toJson());
      final data = res.data;
      return CreateUserResult.fromJson(data);
    } on FirebaseFunctionsException catch (e) {
      throw Exception(_friendlyFunctionsError(e));
    }
  }

  String _friendlyFunctionsError(FirebaseFunctionsException e) {
    // Surface safe, user-friendly messages. Keep fallbacks generic.
    return switch (e.code) {
      'unauthenticated' => 'You must be signed in.',
      'permission-denied' => 'You do not have permission to perform this action.',
      'invalid-argument' => e.message ?? 'Invalid input. Please review the form.',
      'already-exists' => e.message ?? 'Email is already in use.',
      'failed-precondition' => e.message ?? 'Operation not allowed right now.',
      _ => e.message ?? 'Request failed. Please try again.',
    };
  }
}

