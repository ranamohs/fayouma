class TripDetailResponse {
  final bool status;
  final String message;
  final TripDetailModel? data;

  TripDetailResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory TripDetailResponse.fromJson(Map<String, dynamic> json, String languageCode) {
    return TripDetailResponse(
      status: json['status'] ?? false,
      message: json['message'] is Map ? (json['message'][languageCode] ?? '') : (json['message'] ?? ''),
      data: json['data'] != null ? TripDetailModel.fromJson(json['data']) : null,
    );
  }
}

class TripDetailModel {
  final int id;
  final DriverModel? driver;
  final PointModel startPoint;
  final PointModel endPoint;
  final String departureTime;
  final int seats;
  final int? bookingId;
  final int bookedSeats;
  final int availableSeats;
  final String status;
  final String type;
  final double price;
  final String? priceFormatted;
  final DiscountModel? discount;
  final double appPrice;
  final double driverPrice;
  final String appPriceFormatted;
  final String driverPriceFormatted;
  final String createdAt;

  TripDetailModel({
    required this.id,
    this.driver,
    required this.startPoint,
    required this.endPoint,
    required this.departureTime,
    required this.seats,
    this.bookingId,
    required this.bookedSeats,
    required this.availableSeats,
    required this.status,
    required this.type,
    required this.price,
    this.priceFormatted,
    this.discount,
    required this.appPrice,
    required this.driverPrice,
    required this.appPriceFormatted,
    required this.driverPriceFormatted,
    required this.createdAt,
  });

  factory TripDetailModel.fromJson(Map<String, dynamic> json) {
    return TripDetailModel(
      id: json['id'] ?? 0,
      driver: json['driver'] != null ? DriverModel.fromJson(json['driver']) : null,
      startPoint: PointModel.fromJson(json['start_point'] ?? {}, isStart: true),
      endPoint: PointModel.fromJson(json['end_point'] ?? {}, isStart: false),
      departureTime: json['departure_time'] ?? '',
      seats: json['seats'] ?? 0,
      bookingId: json['booking_id'],
      bookedSeats: json['booked_seats'] ?? 0,
      availableSeats: json['available_seats'] ?? 0,
      status: json['status'] ?? '',
      type: json['type'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      priceFormatted: json['price_formatted'],
      discount: json['discount'] != null ? DiscountModel.fromJson(json['discount']) : null,
      appPrice: (json['app_price'] ?? 0).toDouble(),
      driverPrice: (json['driver_price'] ?? 0).toDouble(),
      appPriceFormatted: json['app_price_formatted'] ?? '',
      driverPriceFormatted: json['driver_price_formatted'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}

class DiscountModel {
  final bool hasDiscount;
  final int? offerId;
  final String? discountType;
  final double discountValue;
  final double discountAmount;
  final double priceBeforeDiscount;
  final double priceAfterDiscount;
  final String priceAfterDiscountFormatted;

  DiscountModel({
    required this.hasDiscount,
    this.offerId,
    this.discountType,
    required this.discountValue,
    required this.discountAmount,
    required this.priceBeforeDiscount,
    required this.priceAfterDiscount,
    required this.priceAfterDiscountFormatted,
  });

  factory DiscountModel.fromJson(Map<String, dynamic> json) {
    return DiscountModel(
      hasDiscount: json['has_discount'] ?? false,
      offerId: json['offer_id'],
      discountType: json['discount_type'],
      discountValue: (json['discount_value'] ?? 0).toDouble(),
      discountAmount: (json['discount_amount'] ?? 0).toDouble(),
      priceBeforeDiscount: (json['price_before_discount'] ?? 0).toDouble(),
      priceAfterDiscount: (json['price_after_discount'] ?? 0).toDouble(),
      priceAfterDiscountFormatted: json['price_after_discount_formatted'] ?? '',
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
      address: isStart ? (json['start_address'] ?? '') : (json['end_address'] ?? ''),
      latitude: isStart ? (json['start_latitude'] ?? 0).toDouble() : (json['end_latitude'] ?? 0).toDouble(),
      longitude: isStart ? (json['start_longitude'] ?? 0).toDouble() : (json['end_longitude'] ?? 0).toDouble(),
    );
  }
}

class DriverModel {
  final int id;
  final String name;
  final String avatar;
  final String email;
  final String phone;
  final String carImg;
  final double averageRating;
  final int ratingsCount;

  DriverModel({
    required this.id,
    required this.name,
    required this.avatar,
    required this.email,
    required this.phone,
    required this.carImg,
    required this.averageRating,
    required this.ratingsCount,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      avatar: json['avatar'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      carImg: json['car_img'] ?? '',
      averageRating: (json['average_rating'] ?? 0).toDouble(),
      ratingsCount: json['ratings_count'] ?? 0,
    );
  }
}
