import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../../core/helper/dumy_list.dart';
import '../cubit/client_trip_cubit.dart';
import '../cubit/client_trip_state.dart';
import '../widgets/client_trip_item_card.dart';

class ClientTripSettingsDetailsView extends StatelessWidget {
  final int settingId;
  final String title;

  const ClientTripSettingsDetailsView({
    super.key,
    required this.settingId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ClientTripCubit()..fetchTripsBySetting(settingId),
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            title,
            style: AppStyles.styleBold16(context).copyWith(color: Colors.black),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: BlocBuilder<ClientTripCubit, ClientTripState>(
          builder: (context, state) {
            final isLoading = state is ClientTripLoading;
            final trips = state is ClientTripLoaded ? state.trips : getDummyTrips();

            if (state is ClientTripError) {
              return Center(child: Text(state.message));
            }

            if (state is ClientTripLoaded && state.trips.isEmpty) {
              return Center(
                child: Text(
                  AppLocalizations.of(context)!.no_trips_found,
                  style: AppStyles.styleMedium16(context),
                ),
              );
            }

            return Skeletonizer(
              enabled: isLoading,
              child: ListView.separated(
                padding: EdgeInsets.all(16.w),
                itemCount: trips.length,
                separatorBuilder: (context, index) => SizedBox(height: 16.h),
                itemBuilder: (context, index) {
                  return ClientTripItemCard(trip: trips[index]);
                },
              ),
            );
          },
        ),
      ),
    );
  }

}
