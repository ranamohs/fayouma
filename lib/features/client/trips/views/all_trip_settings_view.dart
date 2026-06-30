import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/driver/trips/data/trip_setting_model.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../../core/helper/dumy_list.dart';
import '../widgets/trip_setting_grid_card.dart';

class AllTripSettingsView extends StatelessWidget {
  final List<TripSettingModel> settings;
  const AllTripSettingsView({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final isLoading = settings.isEmpty;
    final displayedSettings = isLoading ? getDummySettings() : settings;

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          language.trips_price,
          style: AppStyles.styleBold16(context).copyWith(color: AppColors.primaryColor),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Skeletonizer(
        enabled: isLoading,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: GridView.builder(
            itemCount: displayedSettings.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              mainAxisExtent: 135.h,
            ),
            itemBuilder: (context, index) {
              return TripSettingGridCard(trip: displayedSettings[index]);
            },
          ),
        ),
      ),
    );
  }

}
