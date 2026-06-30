import '../../features/driver/trips/data/trip_detail_model.dart';
import '../../features/driver/trips/data/trip_setting_model.dart';

List<TripDetailModel> getDummyTrips() {
  return List.generate(
    5,
        (index) => TripDetailModel(
      id: index,
      driver: DriverModel(
        id: index,
        name: 'Driver $index',
        avatar: 'https://share-x.net/media/default/avatar.png',
        email: 'driver$index@example.com',
        phone: '+20123456789',
        carImg: 'https://share-x.net/media/default/car.png',
        averageRating: 4.5,
        ratingsCount: 10,
      ),
      startPoint: PointModel(address: 'Cairo', latitude: 30.0, longitude: 31.0),
      endPoint: PointModel(address: 'Alexandria', latitude: 31.0, longitude: 29.0),
      departureTime: DateTime.now().toIso8601String(),
      seats: 4,
      bookedSeats: 0,
      availableSeats: 4,
      status: 'pending',
      type: 'booking',
      price: 100,
      appPrice: 10,
      driverPrice: 90,
      appPriceFormatted: '10 EGP',
      driverPriceFormatted: '90 EGP',
      createdAt: DateTime.now().toIso8601String(),
    ),
  );
}
List<TripSettingModel> getDummySettings() {
  return List.generate(
    4,
        (index) => TripSettingModel(
      id: index,
      startPoint: 'Cairo',
      endPoint: 'Alexandria',
      price: '100',
      appPercentage: '10',
      typePercent: 'fixed',
      appPrice: 10,
      driverPrice: 90,
      createdAt: DateTime.now(),
    ),
  );
}

TripDetailModel getDummyTrip() {
  return TripDetailModel(
    id: 0,
    driver: DriverModel(
      id: 0,
      name: 'Driver',
      avatar: 'https://share-x.net/media/default/avatar.png',
      email: '',
      phone: '',
      carImg: 'https://share-x.net/media/default/car.png',
      averageRating: 0,
      ratingsCount: 0,
    ),
    startPoint: PointModel(address: 'Start', latitude: 0, longitude: 0),
    endPoint: PointModel(address: 'End', latitude: 0, longitude: 0),
    departureTime: DateTime.now().toIso8601String(),
    seats: 0,
    bookedSeats: 0,
    availableSeats: 0,
    status: 'pending',
    type: 'booking',
    price: 0,
    appPrice: 0,
    driverPrice: 0,
    appPriceFormatted: '',
    driverPriceFormatted: '',
    createdAt: DateTime.now().toIso8601String(),
  );
}
