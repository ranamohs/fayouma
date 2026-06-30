
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/states/empty_widget.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_cubit.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_state.dart';
import 'package:fayouma/features/client/trips/widgets/client_trip_item_card.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:fayouma/core/helper/dumy_list.dart';

class ClientSearchResultsView extends StatefulWidget {
  final String? departureTime;
  final String? latitude;
  final String? longitude;
  final String? address;
  final int? seats;

  const ClientSearchResultsView({
    super.key,
    this.departureTime,
    this.latitude,
    this.longitude,
    this.address,
    this.seats,
  });

  @override
  State<ClientSearchResultsView> createState() => _ClientSearchResultsViewState();
}

class _ClientSearchResultsViewState extends State<ClientSearchResultsView> {
  @override
  void initState() {
    super.initState();
    _fetchResults();
  }

  void _fetchResults() {
    context.read<ClientTripCubit>().fetchAllTrips(
      departureTime: widget.departureTime,
      latitude: widget.latitude,
      longitude: widget.longitude,
      address: widget.address,
      seats: widget.seats,
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xffF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          language.all_trips,
          style: AppStyles.styleSemiBold18(context).copyWith(color: Colors.black),
        ),
      ),
      body: BlocBuilder<ClientTripCubit, ClientTripState>(
        builder: (context, state) {
          if (state is ClientTripError) {
            return Center(child: Text(state.message));
          }

          final isLoading = state is ClientTripLoading;
          final trips = state is ClientTripLoaded ? state.trips : getDummyTrips();

          if (!isLoading && trips.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async => _fetchResults(),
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
              onRefresh: () async => _fetchResults(),
              child: ListView.separated(
                padding: EdgeInsets.all(16.w),
                itemCount: trips.length,
                separatorBuilder: (context, index) => SizedBox(height: 16.h),
                itemBuilder: (context, index) {
                  return ClientTripItemCard(trip: trips[index]);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
