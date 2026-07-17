class HomeResponse {
  final bool status;
  final String message;
  final HomeData data;

  HomeResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory HomeResponse.fromJson(Map<String, dynamic> json, String languageCode) {
    return HomeResponse(
      status: json['status'],
      message: json['message'][languageCode] ?? '',
      data: HomeData.fromJson(json['data']),
    );
  }
}

class HomeData {
  final List<HomeTripModel> today;
  final List<HomeTripModel> tomorrow;
  final List<HomeTripModel> other;

  HomeData({
    required this.today,
    required this.tomorrow,
    required this.other,
  });

  factory HomeData.fromJson(Map<String, dynamic> json) {
    return HomeData(
      today: (json['today'] as List).map((i) => HomeTripModel.fromJson(i)).toList(),
      tomorrow: (json['tomorrow'] as List).map((i) => HomeTripModel.fromJson(i)).toList(),
      other: (json['other'] as List).map((i) => HomeTripModel.fromJson(i)).toList(),
    );
  }
}

class HomeTripModel {
  final int id;
  final PointModel startPoint;
  final PointModel endPoint;
  final String departureTime;
  final int seats;
  final int bookedSeats;
  final int availableSeats;
  final String status;
  final String type;
  final int price;
  final String appPriceFormatted;
  final String driverPriceFormatted;
  final String createdAt;

  HomeTripModel({
    required this.id,
    required this.startPoint,
    required this.endPoint,
    required this.departureTime,
    required this.seats,
    required this.bookedSeats,
    required this.availableSeats,
    required this.status,
    required this.type,
    required this.price,
    required this.appPriceFormatted,
    required this.driverPriceFormatted,
    required this.createdAt,
  });

  factory HomeTripModel.fromJson(Map<String, dynamic> json) {
    return HomeTripModel(
      id: json['id'],
      startPoint: PointModel.fromJson(json['start_point'], isStart: true),
      endPoint: PointModel.fromJson(json['end_point'], isStart: false),
      departureTime: json['departure_time'],
      seats: json['seats'],
      bookedSeats: json['booked_seats'],
      availableSeats: json['available_seats'],
      status: json['status'],
      type: json['type'],
      price: json['price'],
      appPriceFormatted: json['app_price_formatted'],
      driverPriceFormatted: json['driver_price_formatted'],
      createdAt: json['created_at'],
    );
  }
}

class PointModel {
  final String address;
  final double latitude;
  final double longitude;

  PointModel({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory PointModel.fromJson(Map<String, dynamic> json, {required bool isStart}) {
    return PointModel(
      address: isStart ? json['start_address'] : json['end_address'],
      latitude: (isStart ? json['start_latitude'] : json['end_latitude']).toDouble(),
      longitude: (isStart ? json['start_longitude'] : json['end_longitude']).toDouble(),
    );
  }
}
