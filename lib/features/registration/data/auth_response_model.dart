import 'register_model.dart';

class AuthResponse {
  final bool status;
  final Message message;
  final bool success;

  AuthResponse({
    required this.status,
    required this.message,
    required this.success,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      status: json['status'],
      message: Message.fromJson(json['message']),
      success: json['success'],
    );
  }
}
