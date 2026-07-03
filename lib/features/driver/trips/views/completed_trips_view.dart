import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:intl/intl.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import '../../../../core/caching/caching.dart';
import '../../../../core/navigation/navigation.dart';
import '../../../../core/states/empty_widget.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/trip_cubit.dart';
import '../data/trip_detail_model.dart';

class CompletedTripsView extends StatefulWidget {
  const CompletedTripsView({super.key});

  @override
  State<CompletedTripsView> createState() => _CompletedTripsViewState();
}

class _CompletedTripsViewState extends State<CompletedTripsView> {
  @override
  void initState() {
    super.initState();
    context.read<TripCubit>().fetchCompletedTrips();
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final userType = Caching.instance?.readString(CachingKey.USER_TYPE);
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          language.my_rides,
          style: AppStyles.styleBold18(context).copyWith(color: Colors.black),
        ),
      ),
      body: BlocBuilder<TripCubit, TripState>(
        builder: (context, state) {
          if (state is AllTripsLoading) {
            return Skeletonizer(
              enabled: true,
              child: ListView.builder(
                padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
                itemCount: 5,
                itemBuilder: (context, index) => _buildSkeletonItem(),
              ),
            );
          } else if (state is AllTripsLoaded) {
            if (state.trips.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => context.read<TripCubit>().fetchCompletedTrips(),
                color: AppColors.primaryColor,
                child: ListView(
                  children: [
                    SizedBox(height: 100.h),
                    EmptyWidget(title: language.no_completed_rides_found),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () => context.read<TripCubit>().fetchCompletedTrips(),
              color: AppColors.primaryColor,
              child: ListView.builder(
                padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
                itemCount: state.trips.length,
                itemBuilder: (context, index) {
                  return _CompletedTripCard(
                    trip: state.trips[index],
                    userType: userType,
                  );
                },
              ),
            );
          } else if (state is AllTripsError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSkeletonItem() {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      height: 150.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
    );
  }
}

class _CompletedTripCard extends StatelessWidget {
  final TripDetailModel trip;
  final String? userType;

  const _CompletedTripCard({required this.trip, this.userType});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final departureDate = DateTime.parse(trip.departureTime);
    final timeFormat = DateFormat('hh:mm a');
    final dateFormat = DateFormat('EEE, d MMM yyyy');

    return InkWell(
        onTap: () {
          if (userType == 'user') {
            NavigationHelper.navigateTo(AppRoute.CLIENT_TRIP_DETAILS,
                arguments: {
                  'tripId': trip.id,
                  'bookingId': trip.bookingId,
                });
          } else {
            NavigationHelper.navigateTo(AppRoute.TRIP_DETAILS,
                arguments: {
                  'tripId': trip.id,
                  'bookingId': trip.bookingId,
                });
          }
        },
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          margin: EdgeInsets.only(bottom: 16.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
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
              // Header: Date and Status
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(IconsaxPlusLinear.calendar_1, size: 18.sp, color: AppColors.primaryColor),
                        SizedBox(width: 8.w),
                        Text(
                          dateFormat.format(departureDate),
                          style: AppStyles.styleMedium14(context).copyWith(color: Colors.grey[700]),
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        language.completed,
                        style: AppStyles.styleMedium12(context).copyWith(color: AppColors.primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Body: Route details
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  children: [
                    // Timeline
                    Column(
                      children: [
                        Icon(Icons.radio_button_checked, color: AppColors.primaryColor, size: 18.sp),
                        Container(
                          width: 2.w,
                          height: 40.h,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [AppColors.primaryColor, AppColors.secondaryColor],
                            ),
                          ),
                        ),
                        Icon(Icons.location_on, color: AppColors.secondaryColor, size: 18.sp),
                      ],
                    ),
                    SizedBox(width: 16.w),
                    // Addresses
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip.startPoint.address,
                            style: AppStyles.styleMedium14(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            timeFormat.format(departureDate),
                            style: AppStyles.styleRegular12(context).copyWith(color: Colors.grey),
                          ),
                          SizedBox(height: 20.h),
                          Text(
                            trip.endPoint.address,
                            style: AppStyles.styleMedium14(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    // Price
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          userType == 'user'
                              ? trip.priceFormatted ?? ""
                              : trip.driverPriceFormatted,
                          style: AppStyles.styleBold18(context)
                              .copyWith(color: AppColors.primaryColor),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "${trip.bookedSeats} ${language.seats}",
                          style: AppStyles.styleRegular12(context)
                              .copyWith(color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Footer: ID and Type
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16.r),
                    bottomRight: Radius.circular(16.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${language.trip_id}: #${trip.id}",
                      style: AppStyles.styleRegular12(context).copyWith(color: Colors.grey[600]),
                    ),
                    Row(
                      children: [
                        Icon(IconsaxPlusLinear.car, size: 14.sp, color: Colors.grey[600]),
                        SizedBox(width: 4.w),
                        Text(
                          trip.type.toUpperCase(),
                          style: AppStyles.styleMedium12(context).copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ));
  }
}
