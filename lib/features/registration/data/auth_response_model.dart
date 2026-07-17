import 'register_model.dart';

class AuthResponse {
  final bool status;
  final Message message;

  AuthResponse({
    required this.status,
    required this.message,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      status: json['status'],
      message: Message.fromJson(json['message']),
    );
  }
}
