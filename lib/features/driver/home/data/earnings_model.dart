class EarningsResponse {
  final bool status;
  final String message;
  final EarningsModel? data;

  EarningsResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory EarningsResponse.fromJson(Map<String, dynamic> json, String languageCode) {
    return EarningsResponse(
      status: json['status'] ?? false,
      message: json['message'] is Map ? (json['message'][languageCode] ?? '') : (json['message'] ?? ''),
      data: json['data'] != null ? EarningsModel.fromJson(json['data']) : null,
    );
  }
}

class EarningsModel {
  final double totalEarnings;
  final String totalEarningsFormatted;
  final int completedBookingsCount;
  final int completedSeatsCount;

  EarningsModel({
    required this.totalEarnings,
    required this.totalEarningsFormatted,
    required this.completedBookingsCount,
    required this.completedSeatsCount,
  });

  factory EarningsModel.fromJson(Map<String, dynamic> json) {
    return EarningsModel(
      totalEarnings: (json['total_earnings'] ?? 0).toDouble(),
      totalEarningsFormatted: json['total_earnings_formatted'] ?? '0.00 EGP',
      completedBookingsCount: json['completed_bookings_count'] ?? 0,
      completedSeatsCount: json['completed_seats_count'] ?? 0,
    );
  }
}
