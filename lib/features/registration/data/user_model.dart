class UserModel {
  final String uid;
  final String userId;
  final String userName;
  final String email;
  final String password;
  final String type;
  final String token;

  UserModel({
    required this.uid,
    required this.userName,
    required this.userId,
    required this.password,
    required this.email,
    required this.type,
    required this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'],
      userId: json['userId'],
      userName: json['userName'],
      email: json['email'],
      password: json['password'],
      type: json['type'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'userId': userId,
      'userName': userName,
      'email': email,
      'password': password,
      'type': type,
      'token': token,
    };
  }
}
