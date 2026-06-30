import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/states/empty_widget.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_cubit.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_state.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../widgets/all_another_trip_list_item.dart';

class AllAnotherTripsView extends StatelessWidget {
  const AllAnotherTripsView({super.key});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (context) => ClientTripCubit()..fetchAllTrips(),
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: AppColors.primaryColor, size: 20.w),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            language.another_trips,
            style: AppStyles.styleBold18(context).copyWith(color: AppColors.primaryColor),
          ),
        ),
        body: BlocBuilder<ClientTripCubit, ClientTripState>(
          builder: (context, state) {
            if (state is ClientTripError) {
              return Center(child: Text(state.message));
            }

            final isLoading = state is ClientTripLoading;
            final trips = state is ClientTripLoaded ? state.trips : [];

            if (!isLoading && trips.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => context.read<ClientTripCubit>().fetchAllTrips(),
                child: ListView(
                  children: [
                    SizedBox(height: 100.h),
                    const EmptyWidget(),
                  ],
                ),
              );
            }

            return Skeletonizer(
              enabled: isLoading,
              child: RefreshIndicator(
                onRefresh: () => context.read<ClientTripCubit>().fetchAllTrips(),
                child: ListView.separated(
                  padding: EdgeInsets.all(16.w),
                  itemCount: isLoading ? 5 : trips.length,
                  separatorBuilder: (context, index) => SizedBox(height: 16.h),
                  itemBuilder: (context, index) {
                    return AllAnotherTripListItemItem(
                      trip: isLoading ? null : trips[index],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
