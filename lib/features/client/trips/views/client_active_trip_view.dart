import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/services/trip_location_listener.dart';
import 'package:fayouma/l10n/app_localizations.dart';

import '../cubit/client_trip_cubit.dart';
import '../cubit/client_trip_state.dart';

class ClientActiveTripView extends StatefulWidget {
  final int tripId;

  const ClientActiveTripView({
    super.key,
    required this.tripId,
  });

  @override
  State<ClientActiveTripView> createState() => _ClientActiveTripViewState();
}

class _ClientActiveTripViewState extends State<ClientActiveTripView> {
  GoogleMapController? _mapController;

  final TripLocationListener _locationListener = TripLocationListener();

  LatLng? _driverLatLng;
  bool _isLocationListenerStarted = false;

  @override
  void initState() {
    super.initState();

    context.read<ClientTripCubit>().fetchTripDetails(widget.tripId);

    _startListeningToDriverLocation();
  }

  void _startListeningToDriverLocation() {
    if (_isLocationListenerStarted) return;

    _isLocationListenerStarted = true;

    _locationListener.listenToDriverLocation(
      tripId: widget.tripId,
      onLocationChanged: (LatLng location) {
        if (!mounted) return;

        setState(() {
          _driverLatLng = location;
        });

        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(location, 16),
        );
      },
    );
  }

  void _onMapCreated({
    required GoogleMapController controller,
    required LatLng startLatLng,
    required LatLng endLatLng,
  }) {
    _mapController = controller;

    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      if (_driverLatLng != null) {
        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(_driverLatLng!, 16),
        );
        return;
      }

      final southwest = LatLng(
        startLatLng.latitude < endLatLng.latitude
            ? startLatLng.latitude
            : endLatLng.latitude,
        startLatLng.longitude < endLatLng.longitude
            ? startLatLng.longitude
            : endLatLng.longitude,
      );

      final northeast = LatLng(
        startLatLng.latitude > endLatLng.latitude
            ? startLatLng.latitude
            : endLatLng.latitude,
        startLatLng.longitude > endLatLng.longitude
            ? startLatLng.longitude
            : endLatLng.longitude,
      );

      _mapController?.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: southwest,
            northeast: northeast,
          ),
          50,
        ),
      );
    });
  }

  Set<Marker> _buildMarkers({
    required AppLocalizations language,
    required LatLng startLatLng,
    required LatLng endLatLng,
  }) {
    return {
      Marker(
        markerId: const MarkerId('start'),
        position: startLatLng,
        infoWindow: InfoWindow(title: language.pickup),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueBlue,
        ),
      ),
      Marker(
        markerId: const MarkerId('end'),
        position: endLatLng,
        infoWindow: InfoWindow(title: language.drop_point),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueRed,
        ),
      ),
      if (_driverLatLng != null)
        Marker(
          markerId: const MarkerId('driver'),
          position: _driverLatLng!,
          infoWindow: const InfoWindow(title: 'Driver'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
    };
  }

  Set<Polyline> _buildPolylines({
    required LatLng startLatLng,
    required LatLng endLatLng,
  }) {
    return {
      Polyline(
        polylineId: const PolylineId('trip_route'),
        points: [
          startLatLng,
          endLatLng,
        ],
        color: AppColors.blueColor,
        width: 5,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        jointType: JointType.round,
      ),
    };
  }

  @override
  void dispose() {
    _locationListener.stopListening();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.scaffold,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: AppColors.primaryColor,
            size: 20.w,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          language.trip,
          style: AppStyles.styleBold18(context).copyWith(
            color: AppColors.primaryColor,
          ),
        ),
      ),
      body: BlocBuilder<ClientTripCubit, ClientTripState>(
        builder: (context, state) {
          if (state is ClientTripLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ClientTripError) {
            return Center(
              child: Text(state.message),
            );
          }

          if (state is! ClientTripLoaded || state.trips.isEmpty) {
            return const SizedBox.shrink();
          }

          final trip = state.trips.first;

          final startLatLng = LatLng(
            trip.startPoint.latitude,
            trip.startPoint.longitude,
          );

          final endLatLng = LatLng(
            trip.endPoint.latitude,
            trip.endPoint.longitude,
          );

          return Stack(
            children: [
              GoogleMap(
                onMapCreated: (controller) => _onMapCreated(
                  controller: controller,
                  startLatLng: startLatLng,
                  endLatLng: endLatLng,
                ),
                initialCameraPosition: CameraPosition(
                  target: _driverLatLng ?? startLatLng,
                  zoom: 13,
                ),
                markers: _buildMarkers(
                  language: language,
                  startLatLng: startLatLng,
                  endLatLng: endLatLng,
                ),
                polylines: _buildPolylines(
                  startLatLng: startLatLng,
                  endLatLng: endLatLng,
                ),
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
              ),

              Positioned(
                left: 16.w,
                right: 16.w,
                top: 16.h,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 12.w,
                        height: 12.w,
                        decoration: BoxDecoration(
                          color: _driverLatLng == null
                              ? Colors.orange
                              : AppColors.primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          _driverLatLng == null
                              ? 'في انتظار تحديث موقع السائق...'
                              : 'السائق يتحرك الآن على الخريطة',
                          style: AppStyles.styleRegular14(context).copyWith(
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(30.r),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'تم بدء الرحلة',
                        style: AppStyles.styleBold18(context).copyWith(
                          color: AppColors.primaryColor,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'يمكنك متابعة موقع السائق مباشرة على الخريطة',
                        textAlign: TextAlign.center,
                        style: AppStyles.styleRegular14(context).copyWith(
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}