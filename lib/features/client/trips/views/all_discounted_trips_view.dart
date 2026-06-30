import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/states/empty_widget.dart';
import 'package:fayouma/features/client/home/cubit/discounted_trip_cubit.dart';
import 'package:fayouma/features/client/home/cubit/discounted_trip_state.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:fayouma/features/client/home/widgets/discounted_trip_card_widget.dart';

class AllDiscountedTripsView extends StatelessWidget {
  const AllDiscountedTripsView({super.key});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (context) => DiscountedTripCubit()..fetchDiscountedTrips(),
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
            language.discounted_trips,
            style: AppStyles.styleBold18(context).copyWith(color: AppColors.primaryColor),
          ),
        ),
        body: BlocBuilder<DiscountedTripCubit, DiscountedTripState>(
          builder: (context, state) {
            if (state is DiscountedTripError) {
              return Center(child: Text(state.message));
            }

            final isLoading = state is DiscountedTripLoading;
            final trips = state is DiscountedTripLoaded ? state.trips : [];

            if (!isLoading && trips.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => context.read<DiscountedTripCubit>().fetchDiscountedTrips(),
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
                onRefresh: () => context.read<DiscountedTripCubit>().fetchDiscountedTrips(),
                child: ListView.separated(
                  padding: EdgeInsets.all(16.w),
                  itemCount: isLoading ? 5 : trips.length,
                  separatorBuilder: (context, index) => SizedBox(height: 16.h),
                  itemBuilder: (context, index) {
                    return DiscountedTripCard(
                      trip: isLoading ? null : trips[index],
                      width: double.infinity,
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
