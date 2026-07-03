import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:intl/intl.dart';

import '../data/trip_detail_model.dart';

class TripItem extends StatelessWidget {
  final TripDetailModel trip;
  final VoidCallback onTap;

  const TripItem({super.key, required this.trip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final departureDate = DateTime.parse(trip.departureTime);
    final timeFormat = DateFormat('hh:mma');
    final dateFormat = DateFormat('dd/MM');

    Color statusColor;
    switch (trip.status.toLowerCase()) {
      case 'completed':
        statusColor = AppColors.primaryColor;
        break;
      case 'pending':
        statusColor = Colors.orange;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        break;
      default:
        statusColor = AppColors.primaryColor;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Column(
              children: [
                Icon(Icons.radio_button_checked, color: statusColor, size: 20.sp),
                Container(
                  width: 2.w,
                  height: 30.h,
                  color: Colors.grey.shade300,
                ),
                Icon(Icons.location_on_outlined, color: statusColor, size: 20.sp),
              ],
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trip.startPoint.address,
                    style: AppStyles.styleMedium14(context).copyWith(color: Colors.black),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    trip.endPoint.address,
                    style: AppStyles.styleMedium14(context).copyWith(color: Colors.black),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    '${timeFormat.format(departureDate).toLowerCase()} ${dateFormat.format(departureDate)}',
                    style: AppStyles.styleRegular12(context).copyWith(color: Colors.grey),
                  ),
                ],
              ),
            ),
            Text(
              trip.driverPriceFormatted,
              style: AppStyles.styleBold16(context).copyWith(color: statusColor),
            ),
          ],
        ),
      ),
    );
  }
}
