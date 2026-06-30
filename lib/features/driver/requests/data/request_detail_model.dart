class RequestDetailResponse {
  final bool status;
  final String message;
  final RequestDetailModel? data;

  RequestDetailResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory RequestDetailResponse.fromJson(Map<String, dynamic> json, String languageCode) {
    return RequestDetailResponse(
      status: json['status'] ?? false,
      message: json['message'] is Map ? (json['message'][languageCode] ?? '') : (json['message'] ?? ''),
      data: json['data'] != null ? RequestDetailModel.fromJson(json['data']) : null,
    );
  }
}

class RequestDetailModel {
  final int bookingId;
  final String status;
  final int seats;
  final String deposit;
  final PassengerModel passenger;
  final RequestTripDetailModel trip;
  final String createdAt;

  RequestDetailModel({
    required this.bookingId,
    required this.status,
    required this.seats,
    required this.deposit,
    required this.passenger,
    required this.trip,
    required this.createdAt,
  });

  factory RequestDetailModel.fromJson(Map<String, dynamic> json) {
    return RequestDetailModel(
      bookingId: json['booking_id'] ?? 0,
      status: json['status'] ?? '',
      seats: json['seats'] ?? 0,
      deposit: json['deposit'] ?? '',
      passenger: PassengerModel.fromJson(json['passenger'] ?? {}),
      trip: RequestTripDetailModel.fromJson(json['trip'] ?? {}),
      createdAt: json['created_at'] ?? '',
    );
  }
}

class PassengerModel {
  final int id;
  final String name;
  final String phone;

  PassengerModel({
    required this.id,
    required this.name,
    required this.phone,
  });

  factory PassengerModel.fromJson(Map<String, dynamic> json) {
    return PassengerModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
    );
  }
}

class RequestTripDetailModel {
  final int id;
  final String from;
  final String to;
  final String departureTime;
  final int seats;
  final int bookingSeats;
  final int bookedSeats;
  final int availableSeats;

  RequestTripDetailModel({
    required this.id,
    required this.from,
    required this.to,
    required this.departureTime,
    required this.seats,
    required this.bookingSeats,
    required this.bookedSeats,
    required this.availableSeats,
  });

  factory RequestTripDetailModel.fromJson(Map<String, dynamic> json) {
    return RequestTripDetailModel(
      id: json['id'] ?? 0,
      from: json['from'] ?? '',
      to: json['to'] ?? '',
      departureTime: json['departure_time'] ?? '',
      seats: json['seats'] ?? 0,
      bookingSeats: json['booking_seats'] ?? 0,
      bookedSeats: json['booked_seats'] ?? 0,
      availableSeats: json['available_seats'] ?? 0,
    );
  }
}
