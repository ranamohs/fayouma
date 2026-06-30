import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/driver/trips/data/trip_detail_model.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/helper/function_helper.dart';
import '../../../../core/resources/app_colors.dart';

class TripDetailsContent extends StatelessWidget {
  final TripDetailModel trip;
  final AppLocalizations l10n;
  final String formattedDate;
  final String formattedTime;

  const TripDetailsContent({
    super.key,
    required this.trip,
    required this.l10n,
    required this.formattedDate,
    required this.formattedTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
            _DriverCard(trip: trip),
            SizedBox(height: 16.h),
            _RouteCard(trip: trip, l10n: l10n),
            SizedBox(height: 16.h),
            _InfoGrid(
              trip: trip,
              l10n: l10n,
              formattedDate: formattedDate,
              formattedTime: formattedTime,
            ),
          ],
        ),
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  final TripDetailModel trip;

  const _DriverCard({required this.trip});

  Future<void> _openChatWithDriver(BuildContext context) async {
    final driver = trip.driver;

    if (driver == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('بيانات السائق غير متاحة')),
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
    final driver = trip.driver;
    final initials = driver?.name
        .trim()
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join() ??
        'DR';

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
              child: driver?.avatar != null && driver!.avatar.isNotEmpty
                  ? CachedNetworkImage(
                imageUrl: driver.avatar,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Center(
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
                  driver?.name ?? 'Driver',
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
                      '${driver?.averageRating.toStringAsFixed(1) ?? '0.0'}'
                          '  (${driver?.ratingsCount ?? 0} تقييم)',
                      style: AppStyles.styleRegular10(context).copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (driver?.phone != null)
            Row(
              children: [
                GestureDetector(
                  onTap: () => launchPhone(driver!.phone),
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
                  onTap: () => _openChatWithDriver(context),
                  child: Container(
                    width: 38.w,
                    height: 38.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Icon(
                      IconsaxPlusBold.messages,
                      size: 18.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  final TripDetailModel trip;
  final AppLocalizations l10n;

  const _RouteCard({required this.trip, required this.l10n});

  Color _statusBgColor(String s) {
    switch (s.toLowerCase()) {
      case 'started':
      case 'completed':
        return Colors.green.shade50;
      case 'cancelled':
        return Colors.red.shade50;
      default:
        return Colors.orange.shade50;
    }
  }

  Color _statusTextColor(String s) {
    switch (s.toLowerCase()) {
      case 'started':
      case 'completed':
        return Colors.green.shade800;
      case 'cancelled':
        return Colors.red.shade800;
      default:
        return Colors.orange.shade800;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = trip.status;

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
            style: AppStyles.styleRegular12(context).copyWith(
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
                      style: AppStyles.styleRegular12(context).copyWith(
                        color: Colors.grey,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            trip.startPoint.address,
                            style: AppStyles.styleMedium12(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: _statusBgColor(status),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            status,
                            style: AppStyles.styleMedium12(context).copyWith(
                              color: _statusTextColor(status),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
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
                      style: AppStyles.styleRegular12(context).copyWith(
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      trip.endPoint.address,
                      style: AppStyles.styleMedium14(context),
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
}

class _InfoGrid extends StatelessWidget {
  final TripDetailModel trip;
  final AppLocalizations l10n;
  final String formattedDate;
  final String formattedTime;

  const _InfoGrid({
    required this.trip,
    required this.l10n,
    required this.formattedDate,
    required this.formattedTime,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.calendar_today_outlined, l10n.date, formattedDate, null),
      (Icons.access_time_outlined, l10n.departure, formattedTime, null),
      (
      Icons.event_seat_outlined,
      l10n.seats,
      '${trip.availableSeats} ${l10n.seats_left}',
      Colors.green.shade700
      ),
      (
      Icons.payments_outlined,
      l10n.price,
      '${trip.price} ${l10n.egp}',
      AppColors.primaryColor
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
                  style: AppStyles.styleRegular12(context).copyWith(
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