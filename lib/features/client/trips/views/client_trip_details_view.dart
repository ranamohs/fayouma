import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../../core/helper/dumy_list.dart';
import '../cubit/client_trip_cubit.dart';
import '../cubit/client_trip_state.dart';
import 'package:fayouma/core/states/error_dialog.dart';
import 'package:fayouma/core/states/success_dialog.dart';

import '../../../../core/widgets/rating_dialog.dart';
import '../widgets/trip_details_content_widget.dart';
import '../widgets/trip_map_section_widget.dart';
import 'booking_dialog_view.dart';

class ClientTripDetailsView extends StatefulWidget {
  final int tripId;
  final int? bookingId;

  const ClientTripDetailsView({
    super.key,
    required this.tripId,
    this.bookingId,
  });

  @override
  State<ClientTripDetailsView> createState() => _ClientTripDetailsViewState();
}

class _ClientTripDetailsViewState extends State<ClientTripDetailsView> {
  GoogleMapController? _mapController;

  void _updateBounds(LatLng start, LatLng end) {
    if (_mapController == null) return;

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            start.latitude < end.latitude ? start.latitude : end.latitude,
            start.longitude < end.longitude ? start.longitude : end.longitude,
          ),
          northeast: LatLng(
            start.latitude > end.latitude ? start.latitude : end.latitude,
            start.longitude > end.longitude ? start.longitude : end.longitude,
          ),
        ),
        20,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (_) => ClientTripCubit()..fetchTripDetails(widget.tripId),
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          title: Text(
            language.trip_details,
            style: AppStyles.styleBold16(context).copyWith(
              color: AppColors.primaryColor,
            ),
          ),
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              color: AppColors.primaryColor,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: BlocConsumer<ClientTripCubit, ClientTripState>(
          listener: (context, state) {
            if (state is ClientTripBookingSuccess) {
              Navigator.pop(context);
              SuccessDialog.show(
                context,
                title: language.successful,
                content: Text(state.message),
              );
            } else if (state is ClientTripBookingError) {
              ErrorDialog.show(context, message: state.message);
            } else if (state is ClientTripRatingSuccess) {
              Navigator.pop(context);
              SuccessDialog.show(
                context,
                title: language.successful,
                content: Text(state.message),
              );
            } else if (state is ClientTripRatingError) {
              ErrorDialog.show(context, message: state.message);
            } else if (state is ClientTripLoaded && state.trips.isNotEmpty) {
              final t = state.trips.first;

              _updateBounds(
                LatLng(t.startPoint.latitude, t.startPoint.longitude),
                LatLng(t.endPoint.latitude, t.endPoint.longitude),
              );
            }
          },
          builder: (context, state) {
            if (state is ClientTripError) {
              return Center(child: Text(state.message));
            }

            final isLoading = state is ClientTripLoading;

            final trip = (state is ClientTripLoaded && state.trips.isNotEmpty)
                ? state.trips.first
                : (state is ClientTripRatingLoading ||
                state is ClientTripRatingSuccess ||
                state is ClientTripRatingError)
                ? (state as dynamic).trips?.first
                : getDummyTrip();

            final departure =
                DateTime.tryParse(trip.departureTime) ?? DateTime.now();

            final language = AppLocalizations.of(context)!;

            final startLatLng = LatLng(
              trip.startPoint.latitude,
              trip.startPoint.longitude,
            );

            final endLatLng = LatLng(
              trip.endPoint.latitude,
              trip.endPoint.longitude,
            );

            return Skeletonizer(
              enabled: isLoading,
              child: Column(
                children: [
                  isLoading
                      ? SizedBox(
                    height: 220.h,
                    child: Container(color: Colors.grey.shade200),
                  )
                      : TripMapSection(
                    startLatLng: startLatLng,
                    endLatLng: endLatLng,
                    onMapCreated: (c) {
                      _mapController = c;
                      _updateBounds(startLatLng, endLatLng);
                    },
                  ),
                  Expanded(
                    child: TripDetailsContent(
                      trip: trip,
                      l10n: language,
                      formattedDate: DateFormat('yyyy.MM.dd').format(departure),
                      formattedTime: DateFormat('hh:mm a').format(departure),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: BlocBuilder<ClientTripCubit, ClientTripState>(
          builder: (context, state) {
            final trip = (state is ClientTripLoaded && state.trips.isNotEmpty)
                ? state.trips.first
                : (state is ClientTripRatingLoading ||
                state is ClientTripRatingSuccess ||
                state is ClientTripRatingError)
                ? (state as dynamic).trips?.first
                : null;

            return Container(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 28.h),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10.r,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: (state is ClientTripLoading ||
                    state is ClientTripRatingLoading ||
                    trip?.status == 'cancelled' ||
                    trip?.status == 'confirmed')
                    ? null
                    : (trip?.status == 'completed')
                    ? (trip?.bookingId != null || widget.bookingId != null
                    ? () {
                  showDialog(
                    context: context,
                    builder: (_) => BlocProvider.value(
                      value: context.read<ClientTripCubit>(),
                      child: BlocBuilder<ClientTripCubit,
                          ClientTripState>(
                        builder: (context, state) {
                          return RatingDialog(
                            isLoading:
                            state is ClientTripRatingLoading,
                            onConfirm: (rate, comment) {
                              context
                                  .read<ClientTripCubit>()
                                  .rateTrip(
                                bookingId: trip!.bookingId ??
                                    widget.bookingId!,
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
                    : () {
                  if (trip != null) {
                    showDialog(
                      context: context,
                      builder: (_) => BlocProvider.value(
                        value: context.read<ClientTripCubit>(),
                        child: BookingDialog(tripId: trip.id),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  disabledBackgroundColor: Colors.grey.shade300,
                  minimumSize: Size(double.infinity, 56.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                child: (state is ClientTripLoading ||
                    state is ClientTripRatingLoading)
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                  trip?.status == 'completed'
                      ? language.rate_trip
                      : language.book_now,
                  style: AppStyles.styleBold16(context).copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}