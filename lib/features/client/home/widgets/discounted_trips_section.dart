import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/driver/trips/data/trip_detail_model.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'discounted_trip_card_widget.dart';

class DiscountedTripsSection extends StatelessWidget {
  final List<TripDetailModel> trips;
  const DiscountedTripsSection({super.key, required this.trips});

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) return const SizedBox.shrink();

    final language = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                language.discounted_trips,
                style: AppStyles.styleBold18(context).copyWith(color: Colors.black),
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed:  () {
                NavigationHelper.navigateTo(AppRoute.ALL_DISCOUNTED_TRIPS);
              },
              child: Text(
                language.all,
                style: AppStyles.styleSemiBold14(context).copyWith(color: Colors.blue),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        SizedBox(
          height: 245.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            scrollDirection: Axis.horizontal,
            itemCount: trips.length,
            separatorBuilder: (context, index) => SizedBox(width: 12.w),
            itemBuilder: (context, index) {
              return DiscountedTripCard(trip: trips[index]);
            },
          ),
        ),
      ],
    );
  }
}
