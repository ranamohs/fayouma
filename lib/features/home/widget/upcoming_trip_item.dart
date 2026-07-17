import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import '../../../../core/resources/app_colors.dart';
import '../data/home_data_model.dart';
import 'package:intl/intl.dart';

class UpcomingTripItem extends StatelessWidget {
  final HomeTripModel trip;
  final Color bgColor;

  const UpcomingTripItem({
    super.key,
    required this.trip,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final departureDate = DateTime.parse(trip.departureTime);
    final timeFormat = DateFormat('h:mm a');
    final dateFormat = DateFormat('yyyy.MM.dd');

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      constraints: BoxConstraints(minHeight: 90.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 40.w,
              alignment: Alignment.center,
              child: Text(
                trip.id.toString(),
                style: AppStyles.styleBold14(context).copyWith(color: AppColors.primaryColor),
              ),
            ),
            Expanded(
              child: Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(trip.endPoint.address, style: AppStyles.styleBold16(context).copyWith(color: Colors.black), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        SizedBox(width: 4.w),
                        Text('${trip.price} ${language.egp} ', style: AppStyles.styleBold16(context).copyWith(color: Colors.orange)),
                      ],
                    ),
                    Text(trip.status, style: AppStyles.styleRegular12(context).copyWith(color: (trip.status.toLowerCase() == 'pending') ? Colors.orange : Colors.green)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(timeFormat.format(departureDate), style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey)),
                        Text(
                            dateFormat.format(departureDate),
                            style: AppStyles.styleBold13(context)
                        )                    ],
                    ),
                    Text('${trip.availableSeats} ${language.seats_left}',
                        style: AppStyles.styleBold13(context).copyWith(
                          color: trip.availableSeats > 0
                              ? Colors.green
                              : Colors.red,
                          fontSize: getResponsiveFontSize(context, fontSize: 10),
                        )),
                  ],
                ),
              ),
            ),
            Container(
              width: 130.w,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadiusDirectional.horizontal(end: Radius.circular(20.r)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildInfoRow('${AppLocalizations.of(context)!.from}:', trip.startPoint.address , context),
                  SizedBox(height: 4.h),
                  _buildInfoRow('${AppLocalizations.of(context)!.to}:', trip.endPoint.address , context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value , BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppStyles.styleRegular12(context).copyWith(color: Colors.white)),
        SizedBox(width: 4.w),
        Expanded(
          child: Text(
            value,
            style: AppStyles.styleRegular12(context).copyWith(color: Colors.white70),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
