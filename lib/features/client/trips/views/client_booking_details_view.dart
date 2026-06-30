import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:intl/intl.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_cubit.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_state.dart';
import 'package:fayouma/features/client/trips/data/my_requests_model.dart';
import '../../../driver/trips/data/trip_detail_model.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/helper/function_helper.dart';

class ClientBookingDetailsView extends StatefulWidget {
  final int bookingId;

  const ClientBookingDetailsView({super.key, required this.bookingId});

  @override
  State<ClientBookingDetailsView> createState() =>
      _ClientBookingDetailsViewState();
}

class _ClientBookingDetailsViewState extends State<ClientBookingDetailsView> {
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    context.read<ClientTripCubit>().fetchBookingDetails(widget.bookingId);
  }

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
        50,
      ),
    );
  }

  Future<void> _openChatWithDriverFromBooking(BookingModel booking) async {
    final driver = booking.driver;
    final trip = booking.trip;

    if (driver == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('بيانات السائق غير متاحة')),
      );
      return;
    }

    if (trip == null || trip.id == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('بيانات الرحلة غير متاحة')),
      );
      return;
    }

    final currentUserId =
        await Caching.instance!.readSecret(CachingKey.USER_ID) ?? '';

    final currentUserName =
        await Caching.instance!.readSecret(CachingKey.USERNAME) ?? '';

    if (currentUserId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('بيانات المستخدم غير موجودة')),
      );
      return;
    }
    debugPrint('OPEN CHAT ID: ${trip.id}_${driver.id}_$currentUserId');
    NavigationHelper.navigateTo(
      AppRoute.CHAT,
      arguments: {
        'tripId': trip.id.toString(),
        'driverId': driver.id.toString(),
        'driverName': driver.name,
        'passengerId': currentUserId,
        'passengerName': currentUserName,
        'currentUserId': currentUserId,
        'currentUserName': currentUserName,
        'userName': driver.name,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          language.ride_details,
          style: AppStyles.styleBold16(context).copyWith(color: Colors.black),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 18.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<ClientTripCubit, ClientTripState>(
        builder: (context, state) {
          if (state is ClientTripLoading) {
            return _buildSkeleton();
          } else if (state is ClientBookingDetailsLoaded) {
            return _buildContent(state.booking);
          } else if (state is ClientTripError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildContent(BookingModel booking) {
    final language = AppLocalizations.of(context)!;
    final departureDate = DateTime.tryParse(booking.trip?.departureTime ?? '');
    final timeFormat = DateFormat('hh:mm a');
    final dateFormat = DateFormat('yyyy.MM.dd');

    final startLatLng = booking.trip?.startPoint != null
        ? LatLng(
      booking.trip!.startPoint!.latitude,
      booking.trip!.startPoint!.longitude,
    )
        : null;

    final endLatLng = booking.trip?.endPoint != null
        ? LatLng(
      booking.trip!.endPoint!.latitude,
      booking.trip!.endPoint!.longitude,
    )
        : null;

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 220.h,
          child: startLatLng != null && endLatLng != null
              ? GoogleMap(
            initialCameraPosition: CameraPosition(
              target: startLatLng,
              zoom: 12,
            ),
            markers: {
              Marker(
                markerId: const MarkerId('start'),
                position: startLatLng,
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueBlue,
                ),
              ),
              Marker(
                markerId: const MarkerId('end'),
                position: endLatLng,
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueRed,
                ),
              ),
            },
            onMapCreated: (c) {
              _mapController = c;
              _updateBounds(startLatLng, endLatLng);
            },
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            myLocationButtonEnabled: false,
          )
              : Container(color: Colors.grey.shade200),
        ),
        Padding(
          padding: EdgeInsets.only(top: 190.h),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.scaffold,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  if (booking.driver != null) ...[
                    _buildDriverCard(booking),
                    SizedBox(height: 16.h),
                  ],

                  _buildRouteCard(booking, language),
                  SizedBox(height: 16.h),

                  _buildInfoGrid(
                    booking,
                    language,
                    dateFormat.format(departureDate ?? DateTime.now()),
                    timeFormat.format(departureDate ?? DateTime.now()),
                  ),

                  if (booking.deposit != null) ...[
                    SizedBox(height: 16.h),
                    Text(
                      language.deposit_receipt,
                      style: AppStyles.styleBold16(context).copyWith(
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    GestureDetector(
                      onTap: () => _showImage(booking.deposit!),
                      child: Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: CachedNetworkImage(
                            imageUrl: booking.deposit!,
                            fit: BoxFit.fitWidth,
                            placeholder: (context, url) => Container(
                              height: 150.h,
                              color: Colors.grey.shade50,
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                          ),
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 24.h),
                  Center(
                    child: Text(
                      '${language.created_at}: ${booking.createdAt}',
                      style: AppStyles.styleMedium10(context).copyWith(
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDriverCard(BookingModel booking) {
    final language = AppLocalizations.of(context)!;
    final DriverModel driver = booking.driver!;
    final initials = driver.name
        .trim()
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24.r),
            child: Container(
              width: 48.w,
              height: 48.w,
              color: AppColors.primaryColor,
              child: driver.avatar.isNotEmpty
                  ? CachedNetworkImage(
                imageUrl: driver.avatar,
                fit: BoxFit.cover,
                errorWidget: (c, u, e) => Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              )
                  : Center(
                child: Text(
                  initials,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driver.name,
                  style: AppStyles.styleBold14(context).copyWith(
                    color: AppColors.primaryColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: Colors.amber.shade600,
                      size: 16.w,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${driver.averageRating.toStringAsFixed(1)} (${driver.ratingsCount} ${language.reviews})',
                      style: AppStyles.styleRegular10(context).copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => launchPhone(driver.phone),
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Icon(
                Icons.phone_outlined,
                size: 18.sp,
                color: AppColors.primaryColor,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: () => _openChatWithDriverFromBooking(booking),
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Icon(
                IconsaxPlusBold.message_2,
                size: 18.sp,
                color: AppColors.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard(BookingModel booking, AppLocalizations l10n) {
    final status = booking.status;
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.ride_details,
            style: AppStyles.styleRegular10(context).copyWith(
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 12.w,
                    height: 12.w,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  Container(
                    width: 1.5.w,
                    height: 32.h,
                    color: Colors.grey.shade300,
                  ),
                ],
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pickup_location,
                      style: AppStyles.styleRegular10(context).copyWith(
                        color: Colors.grey,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            booking.trip?.from ?? '',
                            style: AppStyles.styleMedium14(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        _buildStatusBadge(status),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.grey.shade400,
                    width: 2,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.destination,
                      style: AppStyles.styleRegular10(context).copyWith(
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      booking.trip?.to ?? '',
                      style: AppStyles.styleMedium12(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String s) {
    final language = AppLocalizations.of(context)!;
    Color bg;
    Color text;
    String label;

    switch (s.toLowerCase()) {
      case 'confirmed':
        bg = Colors.green.shade50;
        text = Colors.green.shade800;
        label = language.confirmed;
        break;
      case 'cancelled':
        bg = Colors.red.shade50;
        text = Colors.red.shade800;
        label = language.cancelled;
        break;
      case 'pending':
        bg = Colors.orange.shade50;
        text = Colors.orange.shade800;
        label = language.pending;
        break;
      default:
        bg = Colors.grey.shade100;
        text = Colors.grey.shade800;
        label = s;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        label,
        style: AppStyles.styleMedium10(context).copyWith(
          color: text,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildInfoGrid(
      BookingModel booking,
      AppLocalizations l10n,
      String date,
      String time,
      ) {
    final items = [
      (Icons.calendar_today_outlined, l10n.date, date, null),
      (Icons.access_time_outlined, l10n.departure, time, null),
      (
      Icons.event_seat_outlined,
      l10n.seats,
      '${booking.seats} ${l10n.booked}',
      Colors.blue.shade700
      ),
      (
      Icons.person_outline,
      l10n.available,
      '${booking.trip?.availableSeats ?? 0} ${l10n.seats_left}',
      Colors.green.shade700
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10.w,
      mainAxisSpacing: 10.h,
      childAspectRatio: 2.2,
      children: items
          .map(
            (e) => _InfoTile(
          icon: e.$1,
          label: e.$2,
          value: e.$3,
          valueColor: e.$4,
        ),
      )
          .toList(),
    );
  }

  void _showImage(String url) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      pageBuilder: (context, anim1, anim2) {
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              AppLocalizations.of(context)!.deposit_receipt,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: CachedNetworkImage(
                imageUrl: url,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
                placeholder: (c, u) => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                errorWidget: (c, u, e) => const Icon(
                  Icons.error,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSkeleton() {
    return Skeletonizer(
      enabled: true,
      child: Column(
        children: [
          Container(height: 220.h, color: Colors.grey.shade200),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              child: ListView.builder(
                padding: EdgeInsets.all(20.w),
                itemCount: 3,
                itemBuilder: (c, i) => Container(
                  height: 100.h,
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.w, color: Colors.grey.shade500),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: AppStyles.styleRegular10(context).copyWith(
                    color: Colors.grey.shade500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: AppStyles.styleMedium10(context).copyWith(
                    color: valueColor ?? Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}