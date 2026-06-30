import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:intl/intl.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/driver/trips/data/trip_detail_model.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:shimmer/shimmer.dart';

class AllAnotherTripListItemItem extends StatelessWidget {
  final TripDetailModel? trip;
  const AllAnotherTripListItemItem({super.key, this.trip});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: trip == null ? null : () {
        NavigationHelper.navigateTo(AppRoute.CLIENT_TRIP_DETAILS, arguments: trip!.id);
      },
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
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
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                width: 80.w,
                height: 80.w,
                color: AppColors.primaryColor.withOpacity(0.1),
                child: trip?.driver?.carImg != null && trip!.driver!.carImg.isNotEmpty
                    ? CachedNetworkImage(
                  imageUrl: trip!.driver!.carImg,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(color: Colors.white),
                  ),
                  errorWidget: (context, url, error) => Icon(IconsaxPlusLinear.car, color: AppColors.primaryColor, size: 30.sp),
                )
                    : Icon(IconsaxPlusLinear.car, color: AppColors.primaryColor, size: 30.sp),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "${trip?.startPoint.address ?? '...'} - ${trip?.endPoint.address ?? '...'}",
                          style: AppStyles.styleSemiBold16(context).copyWith(color: Colors.black),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        "${trip?.price ?? '0'} ${language.egp}",
                        style: AppStyles.styleMedium14(context).copyWith(color: AppColors.primaryColor),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Icon(IconsaxPlusLinear.calendar_1, color: Colors.grey, size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(
                        trip != null ? DateFormat('dd MMM yyyy').format(DateTime.parse(trip!.departureTime)) : "...",
                        style: AppStyles.styleRegular12(context).copyWith(color: Colors.grey),
                      ),
                      SizedBox(width: 12.w),
                      Icon(IconsaxPlusLinear.clock, color: Colors.grey, size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(
                        trip != null ? DateFormat('hh:mm a').format(DateTime.parse(trip!.departureTime)) : "...",
                        style: AppStyles.styleRegular12(context).copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10.r),
                        child: Container(
                          width: 20.r,
                          height: 20.r,
                          color: AppColors.primaryColor,
                          child: trip?.driver?.avatar != null && trip!.driver!.avatar.isNotEmpty
                              ? CachedNetworkImage(
                            imageUrl: trip!.driver!.avatar,
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) => Icon(Icons.person, size: 12.sp, color: Colors.white),
                          )
                              : Icon(Icons.person, size: 12.sp, color: Colors.white),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        trip?.driver?.name ?? "...",
                        style: AppStyles.styleMedium12(context).copyWith(color: Colors.black87),
                      ),
                      const Spacer(),
                      Icon(IconsaxPlusBold.star, color: Colors.amber, size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(
                        trip?.driver?.averageRating.toStringAsFixed(1) ?? "0.0",
                        style: AppStyles.styleMedium12(context).copyWith(color: Colors.black),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
