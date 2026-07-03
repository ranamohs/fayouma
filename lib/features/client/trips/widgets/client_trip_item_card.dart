import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/driver/trips/data/trip_detail_model.dart';
import 'package:fayouma/l10n/app_localizations.dart';

class ClientTripItemCard extends StatelessWidget {
  final TripDetailModel trip;
  const ClientTripItemCard({super.key, required this.trip});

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
        statusText = language.started;
        break;
      case 'completed':
        statusColor = Colors.purple;
        statusText = language.completed;
        break;
      default:
        statusColor = AppColors.primaryColor;
        statusText = trip.status;
    }

    return GestureDetector(
      onTap: () {
        NavigationHelper.navigateTo(
          AppRoute.CLIENT_TRIP_DETAILS,
          arguments: trip.id,
        );
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(25.r),
                  child: CachedNetworkImage(
                    imageUrl: trip.driver?.avatar ?? '',
                    width: 50.w,
                    height: 50.w,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: Colors.grey.shade200),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      child: Icon(Icons.person, color: AppColors.primaryColor),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.driver?.name ?? 'Driver',
                        style: AppStyles.styleSemiBold14(context),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 16.w),
                          SizedBox(width: 4.w),
                          Text(
                            '${trip.driver?.averageRating ?? 0} (${trip.driver?.ratingsCount ?? 0} ${language.reviews})',
                            style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        statusText,
                        style: AppStyles.styleSemiBold12(context).copyWith(color: statusColor),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        '${trip.price} ${language.egp}',
                        style: AppStyles.styleSemiBold12(context).copyWith(color: AppColors.secondaryColor),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Column(
                  children: [
                    Icon(IconsaxPlusLinear.location, color: AppColors.primaryColor, size: 20.w),
                    Container(height: 20.h, width: 1.w, color: Colors.grey.shade300),
                    Icon(IconsaxPlusLinear.location, color: Colors.red, size: 20.w),
                  ],
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.startPoint.address,
                        style: AppStyles.styleSemiBold14(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        trip.endPoint.address,
                        style: AppStyles.styleSemiBold14(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Divider(height: 32.h, color: Colors.grey.shade100),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(IconsaxPlusLinear.calendar_1, color: Colors.grey, size: 18.w),
                    SizedBox(width: 6.w),
                    Text(
                      trip.departureTime.split('T')[0],
                      style: AppStyles.styleMedium10(context),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(IconsaxPlusLinear.user, color: Colors.grey, size: 18.w),
                    SizedBox(width: 6.w),
                    Text(
                      '${trip.availableSeats} ${language.seats_left}',
                      style: AppStyles.styleMedium10(context).copyWith(
                        color: trip.availableSeats > 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
