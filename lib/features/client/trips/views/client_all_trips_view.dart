import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_cubit.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_state.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:fayouma/core/states/empty_widget.dart';

import '../widgets/client_request_card_widget.dart';

class ClientAllTripsView extends StatefulWidget {
  const ClientAllTripsView({super.key});

  @override
  State<ClientAllTripsView> createState() => _ClientAllTripsViewState();
}

class _ClientAllTripsViewState extends State<ClientAllTripsView> {
  String? _selectedFilter;

  @override
  void initState() {
    super.initState();
    context.read<ClientTripCubit>().fetchMyRequests();
  }

  Color _getStatusColor(String filter, AppLocalizations language) {
    if (filter == language.pending) return Colors.orange;
    if (filter == language.confirmed) return AppColors.greenColor;
    if (filter == language.cancelled) return Colors.red;
    return AppColors.primaryColor;
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    _selectedFilter ??= language.all;
    final filters = [
      language.all,
      language.pending,
      language.confirmed,
      language.cancelled
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Text(
          language.my_Bookings,
          style: AppStyles.styleBold16(context).copyWith(color: Colors.black),
        ),
      ),
      body: BlocListener<ClientTripCubit, ClientTripState>(
        listener: (context, state) {
          if (state is ClientCancelBookingSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.greenColor),
            );
          } else if (state is ClientCancelBookingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        child: Column(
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
                        boxShadow: isSelected
                            ? [
                          BoxShadow(
                            color: statusColor.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          filter,
                          style: AppStyles.styleMedium12(context).copyWith(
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
              child: BlocBuilder<ClientTripCubit, ClientTripState>(
                builder: (context, state) {
                  if (state is ClientTripLoading) {
                    return _buildSkeletonList();
                  } else if (state is ClientRequestsLoaded) {
                    final displayRequests = state.requests;

                    if (displayRequests.isEmpty) {
                      return RefreshIndicator(
                        onRefresh: () => context.read<ClientTripCubit>().fetchMyRequests(),
                        color: AppColors.primaryColor,
                        child: ListView(
                          children: [
                            SizedBox(height: 100.h),
                            EmptyWidget(title: language.no_trips_found),
                          ],
                        ),
                      );
                    }

                    final filteredRequests = _selectedFilter == language.all
                        ? displayRequests
                        : displayRequests.where((r) {
                      final status = r.status.toLowerCase();
                      if (_selectedFilter == language.pending) return status == 'pending';
                      if (_selectedFilter == language.confirmed) return status == 'confirmed';
                      if (_selectedFilter == language.cancelled) return status == 'cancelled';
                      return true;
                    }).toList();

                    return RefreshIndicator(
                      onRefresh: () => context.read<ClientTripCubit>().fetchMyRequests(),
                      color: AppColors.primaryColor,
                      child: filteredRequests.isEmpty
                          ? ListView(
                        children: [
                          SizedBox(height: 100.h),
                          EmptyWidget(title: language.no_trips_found),
                        ],
                      )
                          : ListView.builder(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        itemCount: filteredRequests.length,
                        itemBuilder: (context, index) {
                          final booking = filteredRequests[index];
                          return ClientRequestCard(
                            booking: booking,
                            isCancelling: state is ClientCancelBookingLoading &&
                                state.bookingId == booking.bookingId,
                            onTap: () {
                              NavigationHelper.navigateTo(
                                AppRoute.CLIENT_BOOKING_DETAILS,
                                arguments: booking.bookingId,
                              );
                            },
                            onCancel: () {
                              context
                                  .read<ClientTripCubit>()
                                  .cancelBooking(booking.bookingId);
                            },
                          );
                        },
                      ),
                    );
                  } else if (state is ClientTripError) {
                    return Center(child: Text(state.message));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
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
