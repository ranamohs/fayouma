import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/states/error_dialog.dart';
import 'package:fayouma/core/states/success_dialog.dart';
import '../../../../core/services/trip_location_listener.dart';
import '../../../../core/services/trip_location_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/trip_cubit.dart';
import '../data/trip_detail_model.dart';

class ActiveTripView extends StatefulWidget {
  final int tripId;

  const ActiveTripView({super.key, required this.tripId});

  @override
  State<ActiveTripView> createState() => _ActiveTripViewState();
}

class _ActiveTripViewState extends State<ActiveTripView> {
  GoogleMapController? _mapController;

  final TripLocationService _locationService = TripLocationService.instance;
  final TripLocationListener _locationListener = TripLocationListener();

  LatLng? _driverLatLng;

  bool _isLocationListenerStarted = false;
  int? _startedSharingForTripId;

  @override
  void initState() {
    super.initState();

    context.read<TripCubit>().fetchTripDetail(widget.tripId);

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
      },
    );
  }

  Future<void> _startSharingLocationIfNeeded(TripDetailModel trip) async {
    if (_startedSharingForTripId == trip.id) return;

    if (trip.status == 'confirmed' || trip.status == 'started') {
      final String? userId = await Caching.instance?.readSecret(
        CachingKey.USER_ID,
      );

      final int? driverId = int.tryParse(userId ?? '');

      if (driverId == null) return;

      _startedSharingForTripId = trip.id;

      await _locationService.startSharingLocation(
        tripId: trip.id,
        driverId: driverId,
      );
    }
  }

  Future<void> _stopSharingLocation(int tripId) async {
    _startedSharingForTripId = null;

    await _locationService.stopSharingLocation(
      tripId: tripId,
    );
  }

  void _onMapCreated(GoogleMapController controller, LatLng start, LatLng end) {
    _mapController = controller;

    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      final southwest = LatLng(
        start.latitude < end.latitude ? start.latitude : end.latitude,
        start.longitude < end.longitude ? start.longitude : end.longitude,
      );

      final northeast = LatLng(
        start.latitude > end.latitude ? start.latitude : end.latitude,
        start.longitude > end.longitude ? start.longitude : end.longitude,
      );

      final bounds = LatLngBounds(
        southwest: southwest,
        northeast: northeast,
      );

      _mapController?.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 50),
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

    return BlocListener<TripCubit, TripState>(
      listener: (context, state) {
        if (state is TripError) {
          showDialog(
            context: context,
            builder: (context) => ErrorDialog(
              title: language.error,
              message: state.message,
            ),
          );
        } else if (state is StartTripSuccess) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _startSharingLocationIfNeeded(state.tripDetail);
          });
        } else if (state is CompleteTripSuccess) {
          _stopSharingLocation(state.tripDetail.id);

          showDialog(
            context: context,
            builder: (context) => SuccessDialog(
              title: language.successful,
              content: Text(state.message),
              onClose: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
            ),
          );

          // Automatically close the dialog and navigate to home after 3 seconds
          Future.delayed(const Duration(seconds: 3), () {
            if (context.mounted) {
              Navigator.popUntil(context, (route) => route.isFirst);
            }
          });
        }
      },
      child: Scaffold(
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
        body: BlocBuilder<TripCubit, TripState>(
          buildWhen: (previous, current) =>
          current is TripLoading ||
              current is TripLoaded ||
              current is StartTripSuccess ||
              current is StartTripLoading ||
              current is CompleteTripLoading ||
              current is CompleteTripSuccess ||
              current is TripError,
          builder: (context, state) {
            if (state is TripLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            TripDetailModel? trip;

            if (state is TripLoaded) {
              trip = state.tripDetail;
            } else if (state is StartTripSuccess) {
              trip = state.tripDetail;
            } else if (state is StartTripLoading) {
              trip = state.tripDetail;
            } else if (state is CompleteTripLoading) {
              trip = state.tripDetail;
            } else if (state is CompleteTripSuccess) {
              trip = state.tripDetail;
            } else if (state is TripError) {
              trip = state.tripDetail;
            }

            if (trip != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _startSharingLocationIfNeeded(trip!);
              });

              final startLatLng = LatLng(
                trip.startPoint.latitude,
                trip.startPoint.longitude,
              );

              final endLatLng = LatLng(
                trip.endPoint.latitude,
                trip.endPoint.longitude,
              );

              return Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        GoogleMap(
                          onMapCreated: (controller) => _onMapCreated(
                            controller,
                            startLatLng,
                            endLatLng,
                          ),
                          initialCameraPosition: CameraPosition(
                            target: startLatLng,
                            zoom: 12,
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
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: trip.status == 'started' ||
                                            trip.status == 'completed'
                                            ? null
                                            : () async {
                                          await _startSharingLocationIfNeeded(
                                            trip!,
                                          );

                                          if (!context.mounted) return;

                                          context
                                              .read<TripCubit>()
                                              .startTrip(trip.id);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                          AppColors.primaryColor,
                                          minimumSize: Size(
                                            double.infinity,
                                            56.h,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(16.r),
                                          ),
                                        ),
                                        child: state is StartTripLoading
                                            ? const CircularProgressIndicator(
                                          color: Colors.white,
                                        )
                                            : Text(
                                          language.startTrip,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: trip.status != 'started'
                                            ? null
                                            : () {
                                          context
                                              .read<TripCubit>()
                                              .completeTrip(trip!.id);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                          AppColors.primaryColor,
                                          minimumSize: Size(
                                            double.infinity,
                                            56.h,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(16.r),
                                          ),
                                        ),
                                        child: state is CompleteTripLoading
                                            ? const CircularProgressIndicator(
                                          color: Colors.white,
                                        )
                                            : Text(
                                          language.completeTrip,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}