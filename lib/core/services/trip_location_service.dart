import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:geolocator/geolocator.dart';

class TripLocationService {
  TripLocationService._();

  static final TripLocationService instance = TripLocationService._();

  final FirebaseDatabase _database = FirebaseDatabase.instance;

  StreamSubscription<Position>? _positionSubscription;

  bool get isSharing => _positionSubscription != null;

  Future<bool> _handleLocationPermission() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  Future<void> startSharingLocation({
    required int tripId,
    required int driverId,
  }) async {
    if (_positionSubscription != null) return;

    final bool hasPermission = await _handleLocationPermission();

    if (!hasPermission) return;

    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 20,
    );

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) async {
      await _database.ref('active_trips/$tripId/driver_location').set({
        'driver_id': driverId,
        'lat': position.latitude,
        'lng': position.longitude,
        'heading': position.heading,
        'speed': position.speed,
        'updated_at': ServerValue.timestamp,
      });
    });
  }

  Future<void> stopSharingLocation({
    required int tripId,
  }) async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;

    await _database.ref('active_trips/$tripId/driver_location').remove();
  }
}