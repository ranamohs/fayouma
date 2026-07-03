import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/states/error_dialog.dart';
import 'package:fayouma/core/states/success_dialog.dart';
import 'package:fayouma/core/widgets/rating_dialog.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../cubit/trip_cubit.dart';
import '../data/trip_detail_model.dart';

class TripDetailsView extends StatefulWidget {
  final int tripId;
  final int? bookingId;
  const TripDetailsView({super.key, required this.tripId, this.bookingId});

  @override
  State<TripDetailsView> createState() => _TripDetailsViewState();
}

class _TripDetailsViewState extends State<TripDetailsView> {
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    context.read<TripCubit>().fetchTripDetail(widget.tripId);
  }

  void _onMapCreated(GoogleMapController controller, LatLng start, LatLng end) {
    _mapController = controller;
    Future.delayed(const Duration(milliseconds: 500), () {
      final southwest = LatLng(
        start.latitude < end.latitude ? start.latitude : end.latitude,
        start.longitude < end.longitude ? start.longitude : end.longitude,
      );
      final northeast = LatLng(
        start.latitude > end.latitude ? start.latitude : end.latitude,
        start.longitude > end.longitude ? start.longitude : end.longitude,
      );
      final bounds = LatLngBounds(southwest: southwest, northeast: northeast);
      _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    });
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
          icon: Icon(Icons.arrow_back_ios, color: AppColors.primaryColor, size: 20.w),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          language.trip,
          style: AppStyles.styleBold18(context).copyWith(color: AppColors.primaryColor),
        ),
      ),
      body: BlocListener<TripCubit, TripState>(
        listener: (context, state) {
          if (state is ConfirmTripSuccess) {
            NavigationHelper.navigateTo(
              AppRoute.ACTIVE_TRIP,
              arguments: state.tripDetail.id,
              replace: true,
            );
          } else if (state is RateTripSuccess) {
            Navigator.pop(context); // Close RatingDialog
            SuccessDialog.show(context, title: language.successful, content: Text(state.message));
          } else if (state is RateTripError) {
            ErrorDialog.show(context, message: state.message);
          }
        },
        child: BlocBuilder<TripCubit, TripState>(
          buildWhen: (previous, current) =>
          current is TripLoading ||
              current is TripLoaded ||
              current is ConfirmTripSuccess ||
              current is ConfirmTripLoading ||
              current is CancelTripLoading ||
              current is TripError ||
              current is RateTripLoading ||
              current is RateTripSuccess ||
              current is RateTripError,
          builder: (context, state) {
            if (state is TripLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            TripDetailModel? trip;
            if (state is TripLoaded) {
              trip = state.tripDetail;
            } else if (state is ConfirmTripSuccess) {
              trip = state.tripDetail;
            } else if (state is ConfirmTripLoading) {
              trip = state.tripDetail;
            } else if (state is CancelTripLoading) {
              trip = state.tripDetail;
            } else if (state is TripError) {
              trip = state.tripDetail;
            } else if (state is RateTripLoading) {
              trip = state.tripDetail;
            } else if (state is RateTripSuccess) {
              trip = state.tripDetail;
            } else if (state is RateTripError) {
              trip = state.tripDetail;
            }

            if (trip != null) {
              final departureDate = DateTime.parse(trip.departureTime);
              final startLatLng = LatLng(trip.startPoint.latitude, trip.startPoint.longitude);
              final endLatLng = LatLng(trip.endPoint.latitude, trip.endPoint.longitude);

              return Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        GoogleMap(
                          onMapCreated: (controller) => _onMapCreated(controller, startLatLng, endLatLng),
                          initialCameraPosition: CameraPosition(target: startLatLng, zoom: 12),
                          markers: {
                            Marker(
                              markerId: const MarkerId('start'),
                              position: startLatLng,
                              infoWindow: InfoWindow(title: language.pickup),
                              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                            ),
                            Marker(
                              markerId: const MarkerId('end'),
                              position: endLatLng,
                              infoWindow: InfoWindow(title: language.drop_point),
                              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                            ),
                          },
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: EdgeInsets.all(20.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10.r),
                                      ),
                                      child: Text(
                                        trip.status.toUpperCase(),
                                        style: AppStyles.styleBold13(context).copyWith(color: AppColors.primaryColor),
                                      ),
                                    ),
                                    Text(
                                      trip.driverPriceFormatted,
                                      style: AppStyles.styleBold20(context).copyWith(color: AppColors.primaryColor),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20.h),
                                _buildRouteInfo(context, trip, departureDate, language),
                                SizedBox(height: 24.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildInfoTile(
                                        context,
                                        language.seats,
                                        '${trip.seats} Total',
                                        IconsaxPlusLinear.user,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: _buildInfoTile(
                                        context,
                                        'Booked',
                                        '${trip.bookedSeats} Seats',
                                        IconsaxPlusLinear.tick_circle,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 30.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: (trip.status == 'cancelled')
                                            ? null
                                            : (trip.status == 'completed')
                                            ? (trip.bookingId != null || widget.bookingId != null
                                            ? () {
                                          showDialog(
                                            context: context,
                                            builder: (_) => BlocProvider.value(
                                              value: context.read<TripCubit>(),
                                              child: BlocBuilder<TripCubit, TripState>(
                                                builder: (context, state) {
                                                  return RatingDialog(
                                                    isLoading: state is RateTripLoading,
                                                    onConfirm: (rate, comment) {
                                                      context.read<TripCubit>().rateTrip(
                                                        bookingId: trip!.bookingId ?? widget.bookingId!,
                                                        rate: rate,
                                                        comment: comment,
                                                      );
                                                    },
                                                  );
                                                },
                                              ),
                                            ),
                                          );
                                        }
                                            : null)
                                            : (trip.status == 'confirmed')
                                            ? () => NavigationHelper.navigateTo(AppRoute.ACTIVE_TRIP,
                                            arguments: widget.tripId, replace: true)
                                            : () => context.read<TripCubit>().confirmTrip(trip!.id),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                          trip.status == 'completed' ? AppColors.primaryColor : AppColors.primaryColor,
                                          minimumSize: Size(double.infinity, 56.h),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                                        ),
                                        child: state is ConfirmTripLoading || state is RateTripLoading
                                            ? const CircularProgressIndicator(color: Colors.white)
                                            : Text(
                                          trip.status == 'completed'
                                              ? language.rate_trip
                                              : trip.status == 'confirmed'
                                              ? language.continue_btn
                                              : language.confirm,
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                    if (trip.status != 'completed') ...[
                                      SizedBox(width: 12.w),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.offRedColor.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(16.r),
                                        ),
                                        child: IconButton(
                                          icon: state is CancelTripLoading
                                              ? const CircularProgressIndicator()
                                              : Icon(Icons.close, color: AppColors.offRedColor),
                                          onPressed: (trip.status == 'cancelled')
                                              ? null
                                              : () => context.read<TripCubit>().cancelTrip(trip!.id),
                                          padding: EdgeInsets.all(16.w),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                SizedBox(height: 30.h),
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

  Widget _buildRouteInfo(BuildContext context, dynamic trip, DateTime departureDate, AppLocalizations language) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(Icons.radio_button_checked, color: AppColors.primaryColor, size: 20.sp),
            Container(width: 1.5.w, height: 40.h, color: Colors.grey.shade300),
            Icon(Icons.location_on, color: AppColors.offRedColor, size: 20.sp),
          ],
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${language.pick_up_point} • ${DateFormat('hh:mm a').format(departureDate)}',
                style: AppStyles.styleMedium12(context).copyWith(color: Colors.grey),
              ),
              Text(trip.startPoint.address, style: AppStyles.styleSemiBold16(context), maxLines: 1, overflow: TextOverflow.ellipsis),
              SizedBox(height: 24.h),
              Text(language.drop_point, style: AppStyles.styleMedium12(context).copyWith(color: Colors.grey)),
              Text(trip.endPoint.address, style: AppStyles.styleSemiBold16(context), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(BuildContext context, String label, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.scaffold,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryColor, size: 20.w),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppStyles.styleRegular10(context)),
              Text(value, style: AppStyles.styleSemiBold14(context)),
            ],
          ),
        ],
      ),
    );
  }
}
