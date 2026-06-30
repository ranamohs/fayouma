
import 'package:fayouma/features/driver/trips/data/trip_detail_model.dart';

class AllTripsResponse {
  final bool status;
  final String message;
  final List<TripDetailModel> data;

  AllTripsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory AllTripsResponse.fromJson(Map<String, dynamic> json, String languageCode) {
    return AllTripsResponse(
      status: json['status'] ?? false,
      message: json['message'] is Map ? (json['message'][languageCode] ?? '') : (json['message'] ?? ''),
      data: json['data'] != null
          ? (json['data'] as List).map((e) => TripDetailModel.fromJson(e)).toList()
          : [],
    );
  }
}