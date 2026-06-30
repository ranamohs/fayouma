class PassengerRequestsResponse {
  final bool status;
  final String message;
  final List<PassengerRequestModel> data;

  PassengerRequestsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory PassengerRequestsResponse.fromJson(Map<String, dynamic> json, String languageCode) {
    return PassengerRequestsResponse(
      status: json['status'] ?? false,
      message: json['message'] is Map ? (json['message'][languageCode] ?? '') : (json['message'] ?? ''),
      data: json['data'] != null
          ? (json['data'] as List).map((i) => PassengerRequestModel.fromJson(i)).toList()
          : [],
    );
  }
}

class PassengerRequestModel {
  final int bookingId;
  final String status;
  final int seats;
  final dynamic deposit;
  final PassengerModel passenger;
  final RequestTripModel trip;
  final String createdAt;

  PassengerRequestModel({
    required this.bookingId,
    required this.status,
    required this.seats,
    this.deposit,
    required this.passenger,
    required this.trip,
    required this.createdAt,
  });

  factory PassengerRequestModel.fromJson(Map<String, dynamic> json) {
    return PassengerRequestModel(
      bookingId: json['booking_id'] ?? 0,
      status: json['status'] ?? '',
      seats: json['seats'] ?? 0,
      deposit: json['deposit'],
      passenger: PassengerModel.fromJson(json['passenger'] ?? {}),
      trip: RequestTripModel.fromJson(json['trip'] ?? {}),
      createdAt: json['created_at'] ?? '',
    );
  }
}

class PassengerModel {
  final int id;
  final String name;
  final String phone;
  final String? avatar;

  PassengerModel({
    required this.id,
    required this.name,
    required this.phone,
    this.avatar,
  });

  factory PassengerModel.fromJson(Map<String, dynamic> json) {
    return PassengerModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      avatar: json['avatar'],
    );
  }
}

class RequestTripModel {
  final int id;
  final String from;
  final String to;
  final String departureTime;
  final int availableSeats;

  RequestTripModel({
    required this.id,
    required this.from,
    required this.to,
    required this.departureTime,
    required this.availableSeats,
  });

  factory RequestTripModel.fromJson(Map<String, dynamic> json) {
    return RequestTripModel(
      id: json['id'] ?? 0,
      from: json['from'] ?? '',
      to: json['to'] ?? '',
      departureTime: json['departure_time'] ?? '',
      availableSeats: json['available_seats'] ?? 0,
    );
  }
}
