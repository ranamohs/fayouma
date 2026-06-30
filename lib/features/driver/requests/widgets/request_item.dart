import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:intl/intl.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import '../../../../core/resources/app_colors.dart';
import '../../home/data/passenger_request_model.dart';
import '../views/request_details_sheet.dart';

class RequestItem extends StatelessWidget {
  final PassengerRequestModel request;
  const RequestItem({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    DateTime departureDateTime = DateTime.parse(request.trip.departureTime);
    String formattedDate = DateFormat('EEE, MMM d, yyyy').format(departureDateTime);
    String formattedTime = DateFormat('hh:mm a').format(departureDateTime);

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => RequestDetailsSheet(
            bookingId: request.bookingId    ,
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primaryColor.withOpacity(0.2), width: 2),
                          ),
                          child: CircleAvatar(
                            radius: 20.r,
                            backgroundColor: Colors.white,
                            backgroundImage: request.passenger.avatar != null && request.passenger.avatar!.isNotEmpty
                                ? CachedNetworkImageProvider(request.passenger.avatar!)
                                : null,
                            child: (request.passenger.avatar == null || request.passenger.avatar!.isEmpty)
                                ? Icon(IconsaxPlusLinear.user, size: 20.sp, color: AppColors.primaryColor)
                                : null,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(request.passenger.name, style: AppStyles.styleBold14(context).copyWith(color: Colors.black87)),
                            Row(
                              children: [
                                Icon(IconsaxPlusLinear.mobile, size: 12.sp, color: Colors.grey),
                                SizedBox(width: 4.w),
                                Text(request.passenger.phone, style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _getStatusColor(request.status),
                            _getStatusColor(request.status).withOpacity(0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        request.status.toUpperCase(),
                        style: TextStyle(color: Colors.white, fontSize: 8.sp, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.primaryColor.withOpacity(0.05)),
                  ),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(color: AppColors.secondaryColor.withOpacity(0.2), shape: BoxShape.circle),
                            child: Icon(IconsaxPlusBold.location, size: 14.sp, color: AppColors.secondaryColor),
                          ),
                          Container(
                            height: 24.h,
                            width: 2.w,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [AppColors.secondaryColor.withOpacity(0.5), AppColors.primaryColor.withOpacity(0.5)],
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(color: AppColors.primaryColor.withOpacity(0.2), shape: BoxShape.circle),
                            child: Icon(IconsaxPlusBold.location, size: 14.sp, color: AppColors.primaryColor),
                          ),
                        ],
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(language.from, style: TextStyle(color: AppColors.secondaryColor, fontSize: 10.sp, fontWeight: FontWeight.bold)),
                                Text(request.trip.from, style: AppStyles.styleMedium10(context).copyWith(color: Colors.black87)),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(language.to, style: TextStyle(color: AppColors.secondaryColor, fontSize: 10.sp, fontWeight: FontWeight.bold)),
                                Text(request.trip.to, style: AppStyles.styleSemiBold14(context).copyWith(color: Colors.black87)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Flexible(child: _buildEnhancedDetailItem(IconsaxPlusLinear.calendar_1, formattedDate, Colors.blue, context)),
                    SizedBox(width: 8.w),
                    Flexible(child: _buildEnhancedDetailItem(IconsaxPlusLinear.clock, formattedTime, Colors.purple, context)),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Row(
                        children: [
                          Icon(IconsaxPlusBold.user_tag, size: 14.sp, color: Colors.white),
                          SizedBox(width: 6.w),
                          Text(
                            '${request.seats} ${language.seats}',
                            style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  Widget _buildEnhancedDetailItem(IconData icon, String text, Color color, BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Icon(icon, size: 10.sp, color: color),
          SizedBox(width: 6.w),
          Flexible(
            child: Text(
              text,
              style: AppStyles.styleMedium10(context).copyWith(color: Colors.black87),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
