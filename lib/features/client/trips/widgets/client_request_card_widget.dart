import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:intl/intl.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/client/trips/data/my_requests_model.dart';
import 'package:fayouma/l10n/app_localizations.dart';

class ClientRequestCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback? onCancel;
  final VoidCallback? onTap;
  final bool isCancelling;

  const ClientRequestCard({
    super.key,
    required this.booking,
    this.onCancel,
    this.onTap,
    this.isCancelling = false,
  });

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final departureDate = DateTime.tryParse(booking.trip?.departureTime ?? '');
    final timeFormat = DateFormat('hh:mm a');
    final dateFormat = DateFormat('MMM dd, yyyy');

    Color statusColor;
    String statusText;
    switch (booking.status.toLowerCase()) {
      case 'confirmed':
        statusColor = AppColors.greenColor;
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
      case 'completed':
        statusColor = AppColors.primaryColor;
        statusText = language.completed;
        break;
      default:
        statusColor = AppColors.primaryColor;
        statusText = booking.status;
    }

    Color tripStatusColor;
    String tripStatusText;
    switch (booking.trip?.status.toLowerCase()) {
      case 'confirmed':
        tripStatusColor = AppColors.greenColor;
        tripStatusText = language.confirmed;
        break;
      case 'pending':
        tripStatusColor = Colors.orange;
        tripStatusText = language.pending;
        break;
      case 'cancelled':
        tripStatusColor = Colors.red;
        tripStatusText = language.cancelled;
        break;
      case 'completed':
        tripStatusColor = AppColors.primaryColor;
        tripStatusText = language.completed;
        break;
      case 'started':
        tripStatusColor = Colors.blue;
        tripStatusText = language.started;
        break;
      default:
        tripStatusColor = AppColors.primaryColor;
        tripStatusText = booking.trip?.status ?? '';
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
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
            // Top Bar: Date and Status
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.05),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(IconsaxPlusLinear.calendar_2, size: 16.sp, color: AppColors.primaryColor),
                      ),
                      SizedBox(width: 8.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (departureDate != null) ...[
                            Text(dateFormat.format(departureDate), style: AppStyles.styleMedium12(context)),
                            Text(timeFormat.format(departureDate), style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey)),
                          ] else
                            Text(booking.createdAt, style: AppStyles.styleMedium12(context)),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${language.trip_status_now}: ',
                            style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: tripStatusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              tripStatusText,
                              style: AppStyles.styleMedium10(context).copyWith(color: tripStatusColor),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Text(
                            '${language.your_booking_status}: ',
                            style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              statusText,
                              style: AppStyles.styleMedium10(context).copyWith(color: statusColor),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Route
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  Column(
                    children: [
                      Icon(Icons.radio_button_checked, color: Colors.blue, size: 14.sp),
                      Container(width: 1, height: 30.h, color: Colors.grey.shade300),
                      Icon(Icons.location_on, color: Colors.redAccent, size: 14.sp),
                    ],
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.trip?.from ?? '',
                          style: AppStyles.styleMedium12(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 20.h),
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
            ),
            // Footer: Seats and Cancel Button
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20.r),
                  bottomRight: Radius.circular(20.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(IconsaxPlusLinear.user, size: 16.sp, color: Colors.grey[600]),
                      SizedBox(width: 4.w),
                      Text(
                        '${booking.seats} ${language.seats}',
                        style: AppStyles.styleMedium12(context).copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  if (booking.status.toLowerCase() == 'pending')
                    isCancelling
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : TextButton(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        language.cancel,
                        style: AppStyles.styleSemiBold12(context).copyWith(color: Colors.red),
                      ),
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
