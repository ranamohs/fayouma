import '../../../driver/trips/data/trip_detail_model.dart';

class MyRequestsResponse {
  final bool status;
  final String message;
  final List<BookingModel> data;

  MyRequestsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory MyRequestsResponse.fromJson(Map<String, dynamic> json, String languageCode) {
    return MyRequestsResponse(
      status: json['status'] ?? false,
      message: json['message'] is Map ? (json['message'][languageCode] ?? '') : (json['message'] ?? ''),
      data: json['data'] != null
          ? (json['data'] as List).map((i) => BookingModel.fromJson(i)).toList()
          : [],
    );
  }
}

class BookingDetailsResponse {
  final bool status;
  final String message;
  final BookingModel? data;

  BookingDetailsResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory BookingDetailsResponse.fromJson(Map<String, dynamic> json, String languageCode) {
    return BookingDetailsResponse(
      status: json['status'] ?? false,
      message: json['message'] is Map ? (json['message'][languageCode] ?? '') : (json['message'] ?? ''),
      data: json['data'] != null ? BookingModel.fromJson(json['data']) : null,
    );
  }
}

class BookingModel {
  final int bookingId;
  final String status;
  final int seats;
  final String? deposit;
  final PassengerModel? passenger;
  final DriverModel? driver;
  final TripBriefModel? trip;
  final String createdAt;

  BookingModel({
    required this.bookingId,
    required this.status,
    required this.seats,
    this.deposit,
    this.passenger,
    this.driver,
    this.trip,
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      bookingId: json['booking_id'] ?? 0,
      status: json['status'] ?? '',
      seats: json['seats'] ?? 0,
      deposit: json['deposit'],
      passenger: json['passenger'] != null ? PassengerModel.fromJson(json['passenger']) : null,
      driver: json['driver'] != null ? DriverModel.fromJson(json['driver']) : null,
      trip: json['trip'] != null ? TripBriefModel.fromJson(json['trip']) : null,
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

class TripBriefModel {
  final int id;
  final String from;
  final String to;
  final String status;
  final PointModel? startPoint;
  final PointModel? endPoint;
  final String departureTime;
  final int seats;
  final int bookingSeats;
  final int bookedSeats;
  final int availableSeats;

  TripBriefModel({
    required this.id,
    required this.from,
    required this.to,
    required this.status,
    this.startPoint,
    this.endPoint,
    required this.departureTime,
    required this.seats,
    required this.bookingSeats,
    required this.bookedSeats,
    required this.availableSeats,
  });

  factory TripBriefModel.fromJson(Map<String, dynamic> json) {
    return TripBriefModel(
      id: json['id'] ?? 0,
      from: json['from'] ?? '',
      to: json['to'] ?? '',
      status: json['status'] ?? '',
      startPoint: json['start_point'] != null
          ? PointModel.fromJson(json['start_point'], isStart: true)
          : null,
      endPoint: json['end_point'] != null
          ? PointModel.fromJson(json['end_point'], isStart: false)
          : null,
      departureTime: json['departure_time'] ?? '',
      seats: json['seats'] ?? 0,
      bookingSeats: json['booking_seats'] ?? 0,
      bookedSeats: json['booked_seats'] ?? 0,
      availableSeats: json['available_seats'] ?? 0,
    );
  }
}
