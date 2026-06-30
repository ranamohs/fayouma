import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/driver/trips/data/trip_detail_model.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import '../../../../core/resources/app_colors.dart';
import 'another_trip_card.dart';

class AnotherTripsSection extends StatelessWidget {
  final List<TripDetailModel> settings;
  const AnotherTripsSection({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    if (settings.isEmpty) return const SizedBox.shrink();

    final language = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                language.another_trips,
                style: AppStyles.styleBold16(context).copyWith(color: Colors.black),
              ),
              TextButton(
                onPressed: () {
                  NavigationHelper.navigateTo(AppRoute.ALL_LIVE_TRIPS);
                },
                child: Text(
                  language.all,
                  style: AppStyles.styleSemiBold12(context).copyWith(color: AppColors.primaryColor),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        SizedBox(
          height: 220.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            scrollDirection: Axis.horizontal,
            itemCount: settings.length > 4 ? 4 : settings.length,
            separatorBuilder: (context, index) => SizedBox(width: 12.w),
            itemBuilder: (context, index) {
              return AnotherTripCard(trip: settings[index]);
            },
          ),
        ),
      ],
    );
  }
}
