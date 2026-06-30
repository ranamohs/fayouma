import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TripLocationListener {
  TripLocationListener();

  final FirebaseDatabase _database = FirebaseDatabase.instance;

  StreamSubscription<DatabaseEvent>? _locationSubscription;

  bool get isListening => _locationSubscription != null;

  void listenToDriverLocation({
    required int tripId,
    required void Function(LatLng location) onLocationChanged,
  }) {
    if (_locationSubscription != null) return;

    _locationSubscription = _database
        .ref('active_trips/$tripId/driver_location')
        .onValue
        .listen((DatabaseEvent event) {
      final Object? value = event.snapshot.value;

      if (value == null || value is! Map) return;

      final double? lat = double.tryParse(value['lat'].toString());
      final double? lng = double.tryParse(value['lng'].toString());

      if (lat == null || lng == null) return;

      onLocationChanged(LatLng(lat, lng));
    });
  }

  Future<void> stopListening() async {
    await _locationSubscription?.cancel();
    _locationSubscription = null;
  }
}