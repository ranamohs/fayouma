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

class DiscountedTripCard extends StatelessWidget {
  final TripDetailModel? trip;
  final double? width;
  const DiscountedTripCard({super.key, this.trip, this.width});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return Container(
      width: width ?? 250.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.red.withOpacity(0.1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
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
                child: trip?.driver?.carImg != null && trip!.driver!.carImg.isNotEmpty
                    ? CachedNetworkImage(
                  imageUrl: trip!.driver!.carImg,
                  height: 130.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(color: Colors.white),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 130.h,
                    color: AppColors.primaryColor.withOpacity(0.1),
                    child: Icon(IconsaxPlusLinear.car, color: AppColors.primaryColor, size: 40.sp),
                  ),
                )
                    : Container(
                  height: 130.h,
                  width: double.infinity,
                  color: AppColors.primaryColor.withOpacity(0.1),
                  child: Icon(IconsaxPlusLinear.car, color: AppColors.primaryColor, size: 40.sp),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(20.r),
                      bottomLeft: Radius.circular(20.r),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(IconsaxPlusBold.percentage_square, color: Colors.white, size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(
                        "OFFER",
                        style: AppStyles.styleBold13(context).copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 10.h,
                left: 10.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        trip?.driver?.averageRating.toStringAsFixed(1) ?? "0.0",
                        style: AppStyles.styleMedium12(context).copyWith(color: Colors.black),
                      ),
                      SizedBox(width: 4.w),
                      Icon(IconsaxPlusBold.star, color: Colors.amber, size: 14.sp),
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
                    Icon(IconsaxPlusLinear.routing, color: Colors.red, size: 18.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        "${trip?.startPoint.address ?? '...'} - ${trip?.endPoint.address ?? '...'}",
                        style: AppStyles.styleSemiBold16(context).copyWith(color: Colors.black),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          language.price,
                          style: AppStyles.styleRegular12(context).copyWith(color: Colors.grey),
                        ),
                        Row(
                          children: [
                            if (trip?.discount?.hasDiscount ?? false) ...[
                              Text(
                                '${trip?.discount?.priceBeforeDiscount ?? trip?.price ?? 0} ${language.egp}',
                                style: AppStyles.styleRegular12(context).copyWith(
                                  color: Colors.grey,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              SizedBox(width: 8.w),
                            ],
                            Text(
                              '${trip?.discount?.priceAfterDiscount ?? trip?.price ?? 0} ${language.egp}',
                              style: AppStyles.styleBold16(context).copyWith(color: Colors.red),
                            ),
                          ],
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: trip == null ? null : () {
                        NavigationHelper.navigateTo(AppRoute.CLIENT_TRIP_DETAILS, arguments: trip!.id);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(12.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryColor.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          language.view_details,
                          style: AppStyles.styleBold13(context).copyWith(color: Colors.white),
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
