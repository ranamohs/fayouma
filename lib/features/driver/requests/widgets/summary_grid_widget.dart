import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import '../data/request_detail_model.dart';

class SummaryGrid extends StatelessWidget {
  final RequestDetailModel request;

  const SummaryGrid({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final departureDateTime = DateTime.parse(request.trip.departureTime);
    final formattedTime = DateFormat('hh:mm a').format(departureDateTime);
    final formattedDate = DateFormat('EEE, MMM d, yyyy').format(departureDateTime);

    return Row(
      children: [
        _buildSummaryCard(
          context,
          language.departure,
          formattedTime,
          subtitle: formattedDate,
          icon: Icons.access_time_filled,
          iconColor: Colors.orange,
        ),
        SizedBox(width: 12.w),
        _buildSummaryCard(
          context,
          language.seats,
          "${request.seats}",
          subtitle: language.booked,
          icon: Icons.airline_seat_recline_normal,
          iconColor: Colors.blue,
        ),
        SizedBox(width: 12.w),
        _buildSummaryCard(
          context,
          language.available,
          "${request.trip.availableSeats}",
          subtitle: language.seats,
          icon: Icons.event_seat,
          iconColor: Colors.green,
        ),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context, String label, String value, {required String subtitle, required IconData icon, required Color iconColor}) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[200]!),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16.sp, color: iconColor),
                SizedBox(width: 6.w),
                Text(label, style: AppStyles.styleMedium10(context).copyWith(color: Colors.grey)),
              ],
            ),
            SizedBox(height: 8.h),
            Text(value, style: AppStyles.styleSemiBold14(context).copyWith(color: Colors.black)),
            Text(subtitle, style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
