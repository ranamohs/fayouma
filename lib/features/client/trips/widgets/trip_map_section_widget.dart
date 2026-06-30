import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TripMapSection extends StatelessWidget {
  final LatLng startLatLng;
  final LatLng endLatLng;
  final void Function(GoogleMapController) onMapCreated;

  const TripMapSection({
    super.key,
    required this.startLatLng,
    required this.endLatLng,
    required this.onMapCreated,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220.h,
      child: GoogleMap(
        onMapCreated: onMapCreated,
        initialCameraPosition: CameraPosition(target: startLatLng, zoom: 12),
        markers: {
          Marker(
            markerId: const MarkerId('start'),
            position: startLatLng,
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueBlue),
          ),
          Marker(
            markerId: const MarkerId('end'),
            position: endLatLng,
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueRed),
          ),
        },
      ),
    );
  }
}