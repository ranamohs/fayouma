class RegisterResponse {
  final bool status;
  final Message message;
  final String token;
  final UserData user;

  RegisterResponse({
    required this.status,
    required this.message,
    required this.token,
    required this.user,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      status: json['status'],
      message: Message.fromJson(json['message']),
      token: json['token'],
      user: UserData.fromJson(json['user']),
    );
  }
}

class Message {
  final String ar;
  final String en;

  Message({required this.ar, required this.en});

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      ar: json['ar'],
      en: json['en'],
    );
  }
}

class UserData {
  final int id;
  final String name;
  final String? avatar;
  final String email;
  final String phone;
  final String? address;
  final String? latitude;
  final String? longitude;
  final String accountType;
  final bool isActive;
  final String? carImg;
  final String? personalCard;
  final String? carLicense;
  final String? drivingLicense;
  final num averageRating;
  final int ratingsCount;

  UserData({
    required this.id,
    required this.name,
    this.avatar,
    required this.email,
    required this.phone,
    this.address,
    this.latitude,
    this.longitude,
    required this.accountType,
    required this.isActive,
    this.carImg,
    this.personalCard,
    this.carLicense,
    this.drivingLicense,
    required this.averageRating,
    required this.ratingsCount,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'],
      name: json['name'],
      avatar: json['avatar'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      accountType: json['account_type'],
      isActive: json['is_active'] is int
          ? json['is_active'] == 1
          : json['is_active'] ?? false,
      carImg: json['car_img'],
      personalCard: json['personal_card'],
      carLicense: json['car_license'],
      drivingLicense: json['driving_license'],
      averageRating: json['average_rating'],
      ratingsCount: json['ratings_count'],
    );
  }
}
