
class TripSettingResponse {
  final bool status;
  final String message;
  final List<TripSettingModel> data;

  TripSettingResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory TripSettingResponse.fromJson(Map<String, dynamic> json, String languageCode) {
    return TripSettingResponse(
      status: json['status'] ?? false,
      message: json['message'] is Map ? (json['message'][languageCode] ?? '') : (json['message'] ?? ''),
      data: json['data'] != null
          ? (json['data'] as List).map((e) => TripSettingModel.fromJson(e)).toList()
          : [],
    );
  }
}

class TripSettingModel {
  final int id;
  final String startPoint;
  final String endPoint;
  final String price;
  final String appPercentage;
  final String typePercent;
  final double appPrice;
  final double driverPrice;
  final DateTime createdAt;

  TripSettingModel({
    required this.id,
    required this.startPoint,
    required this.endPoint,
    required this.price,
    required this.appPercentage,
    required this.typePercent,
    required this.appPrice,
    required this.driverPrice,
    required this.createdAt,
  });

  factory TripSettingModel.fromJson(Map<String, dynamic> json) {
    return TripSettingModel(
      id: json['id'],
      startPoint: json['start_point'],
      endPoint: json['end_point'],
      price: json['price'],
      appPercentage: json['app_percentage'],
      typePercent: json['type_percent'],
      appPrice: (json['app_price'] as num).toDouble(),
      driverPrice: (json['driver_price'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
