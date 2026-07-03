import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/driver/trips/data/trip_detail_model.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:shimmer/shimmer.dart';

class AnotherTripCard extends StatelessWidget {
  final TripDetailModel trip;
  const AnotherTripCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    Color statusColor;
    String statusText;

    switch (trip.status.toLowerCase()) {
      case 'confirmed':
        statusColor = AppColors.primaryColor;
        statusText = language.confirmed;
        break;
      case 'pending':
        statusColor = Colors.orange;
        statusText = language.pending;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusText = language.cancelled;
        break;
      case 'started':
        statusColor = Colors.blue;
        statusText = "Started"; // Fallback if l10n.started is missing
        break;
      case 'completed':
        statusColor = Colors.purple;
        statusText = "Completed"; // Fallback
        break;
      default:
        statusColor = AppColors.primaryColor;
        statusText = trip.status;
    }

    return Container(
      width: 220.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                child: trip.driver?.carImg != null && trip.driver!.carImg.isNotEmpty
                    ? CachedNetworkImage(
                  imageUrl: trip.driver!.carImg,
                  height: 110.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(color: Colors.white),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 110.h,
                    color: AppColors.primaryColor.withOpacity(0.1),
                    child: Icon(IconsaxPlusLinear.car, color: AppColors.primaryColor, size: 40.sp),
                  ),
                )
                    : Container(
                  height: 110.h,
                  width: double.infinity,
                  color: AppColors.primaryColor.withOpacity(0.1),
                  child: Icon(IconsaxPlusLinear.car, color: AppColors.primaryColor, size: 40.sp),
                ),
              ),
              Positioned(
                top: 2.h,
                left: 2.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    statusText,
                    style: AppStyles.styleMedium10(context).copyWith(color: Colors.white),
                  ),
                ),
              ),
              Positioned(
                top: 2.h,
                right: 2.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(IconsaxPlusBold.star, color: Colors.amber, size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(
                        trip.driver?.averageRating.toStringAsFixed(1) ?? "0.0",
                        style: AppStyles.styleMedium12(context).copyWith(color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(IconsaxPlusLinear.routing, color: AppColors.primaryColor, size: 16.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        "${trip.startPoint.address} - ${trip.endPoint.address}",
                        style: AppStyles.styleSemiBold12(context).copyWith(color: Colors.black),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          language.price,
                          style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey),
                        ),
                        Text(
                          '${trip.price} ${language.egp}',
                          style: AppStyles.styleMedium12(context).copyWith(color: AppColors.primaryColor),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () {
                        NavigationHelper.navigateTo(AppRoute.CLIENT_TRIP_DETAILS, arguments: trip.id);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          language.view_details,
                          style: AppStyles.styleMedium10(context).copyWith(color: Colors.white),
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
    );
  }
}
