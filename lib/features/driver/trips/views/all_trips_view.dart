import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:intl/intl.dart';

import '../../../../core/states/empty_widget.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/trip_cubit.dart';
import '../data/trip_detail_model.dart';


class AllTripsView extends StatefulWidget {
  const AllTripsView({super.key});

  @override
  State<AllTripsView> createState() => _AllTripsViewState();
}

class _AllTripsViewState extends State<AllTripsView> {
  String? _selectedFilter;

  @override
  void initState() {
    super.initState();
    context.read<TripCubit>().fetchAllTrips();
  }

  Color _getStatusColor(String filter, AppLocalizations language) {
    if (filter == language.pending) return Colors.orange;
    if (filter == language.confirmed) return AppColors.primaryColor;
    if (filter == language.cancelled) return Colors.red;
    return AppColors.primaryColor;
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    _selectedFilter ??= language.all;
    final filters = [language.all, language.pending, language.confirmed, language.cancelled];

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor:AppColors.white,

        title: Text(
          language.all_trips,
          style: AppStyles.styleBold18(context).copyWith(color: Colors.black),
        ),
      ),
      body: Column(
        children: [
          Container(
            height: 60.h,
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: filters.length,
              itemBuilder: (context, index) {
                final filter = filters[index];
                final isSelected = _selectedFilter == filter;
                final statusColor = _getStatusColor(filter!, language);
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = filter),
                  child: Container(
                    margin: EdgeInsets.only(right: 10.w),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    decoration: BoxDecoration(
                      color: isSelected ? statusColor : Colors.white,
                      borderRadius: BorderRadius.circular(30.r),
                      border: Border.all(
                        color: isSelected ? statusColor : Colors.grey.shade300,
                      ),
                      boxShadow: isSelected ? [
                        BoxShadow(
                          color: statusColor.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ] : null,
                    ),
                    child: Center(
                      child: Text(
                        filter,
                        style: AppStyles.styleMedium14(context).copyWith(
                          color: isSelected ? Colors.white : Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: BlocBuilder<TripCubit, TripState>(
              builder: (context, state) {
                if (state is AllTripsLoading) {
                  return _buildSkeletonList();
                } else if (state is AllTripsLoaded) {
                  final filteredTrips = _selectedFilter == language.all
                      ? state.trips
                      : state.trips.where((t) {
                    final status = t.status.toLowerCase();
                    if (_selectedFilter == language.pending) return status == 'pending';
                    if (_selectedFilter == language.confirmed) return status == 'confirmed';
                    if (_selectedFilter == language.cancelled) return status == 'cancelled';
                    return true;
                  }).toList();

                  return RefreshIndicator(
                    onRefresh: () => context.read<TripCubit>().fetchAllTrips(),
                    color: AppColors.primaryColor,
                    child: filteredTrips.isEmpty
                        ? ListView(
                      children: [
                        SizedBox(height: 100.h),
                        EmptyWidget(title: language.no_trips_found),
                      ],
                    )
                        : ListView.builder(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      itemCount: filteredTrips.length,
                      itemBuilder: (context, index) {
                        return _ModernTripCard(
                          trip: filteredTrips[index],
                          onTap: () {
                            NavigationHelper.navigateTo(
                              AppRoute.TRIP_DETAILS,
                              arguments: filteredTrips[index].id,
                            );
                          },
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
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => NavigationHelper.navigateTo(AppRoute.CREATE_TRIP),
        backgroundColor: AppColors.primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(language.new_trip, style: const TextStyle(color: Colors.white)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      ),
    );
  }

  Widget _buildSkeletonList() {
    return Skeletonizer(
      enabled: true,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        itemCount: 5,
        itemBuilder: (context, index) => Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          height: 160.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
          ),
        ),
      ),
    );
  }
}

class _ModernTripCard extends StatelessWidget {
  final TripDetailModel trip;
  final VoidCallback onTap;

  const _ModernTripCard({required this.trip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final departureDate = DateTime.parse(trip.departureTime);
    final timeFormat = DateFormat('hh:mm a');
    final dateFormat = DateFormat('MMM dd, yyyy');

    Color statusColor;
    switch (trip.status.toLowerCase()) {
      case 'confirmed':
        statusColor = AppColors.primaryColor;
        break;
      case 'pending':
        statusColor = Colors.orange;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        break;
      default:
        statusColor = AppColors.primaryColor;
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
            // Top Bar: Date and Price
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
                          Text(dateFormat.format(departureDate), style: AppStyles.styleMedium14(context)),
                          Text(timeFormat.format(departureDate), style: AppStyles.styleRegular12(context).copyWith(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    trip.driverPriceFormatted,
                    style: AppStyles.styleBold16(context).copyWith(color: AppColors.primaryColor),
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
                          trip.startPoint.address,
                          style: AppStyles.styleMedium14(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                ],
              ),
            ),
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
                      Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        trip.status.toUpperCase(),
                        style: AppStyles.styleMedium12(context).copyWith(color: statusColor),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        language.details,
                        style: AppStyles.styleMedium12(context).copyWith(color: Colors.grey[600]),
                      ),
                      Icon(Icons.arrow_forward_ios, size: 12.sp, color: Colors.grey[400]),
                    ],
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
