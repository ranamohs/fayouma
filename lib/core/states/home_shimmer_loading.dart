import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../features/driver/home/data/home_data_model.dart';
import '../../features/driver/home/widget/upcoming_trip_item.dart';


class HomeShimmerLoading extends StatelessWidget {
  const HomeShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer.sliver(
      enabled: true,
      child: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            return UpcomingTripItem(
              bgColor: Colors.white,
              trip: HomeTripModel(
                id: 0,
                startPoint: PointModel(address: 'Loading From', latitude: 0, longitude: 0),
                endPoint: PointModel(address: 'Loading To', latitude: 0, longitude: 0),
                departureTime: '2026-05-13 17:01',
                seats: 1,
                bookedSeats: 0,
                availableSeats: 1,
                status: 'pending',
                type: 'type',
                price: 0,
                appPriceFormatted: '0',
                driverPriceFormatted: '0',
                createdAt: '2026-05-13 14:11',
              ),
            );
          },
          childCount: 2,
        ),
      ),
    );
  }
}
