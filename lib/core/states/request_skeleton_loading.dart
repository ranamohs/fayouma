import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';


import '../../features/driver/home/data/passenger_request_model.dart';
import '../../features/driver/requests/widgets/request_item.dart';

class RequestSkeletonLoading extends StatelessWidget {
  final int itemCount;
  const RequestSkeletonLoading({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        itemBuilder: (context, index) => RequestItem(
          request: PassengerRequestModel(
            bookingId: 0,
            status: 'pending',
            seats: 1,
            createdAt: '2026-05-13 14:11',
            passenger: PassengerModel(id: 0, name: 'Loading Name', phone: '0123456789'),
            trip: RequestTripModel(
              id: 0,
              from: 'Loading From',
              to: 'Loading To',
              departureTime: '2026-05-13 17:01',
              availableSeats: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class SliverRequestSkeletonLoading extends StatelessWidget {
  final int itemCount;
  const SliverRequestSkeletonLoading({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer.sliver(
      enabled: true,
      child: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            return RequestItem(
              request: PassengerRequestModel(
                bookingId: 0,
                status: 'pending',
                seats: 1,
                createdAt: '2026-05-13 14:11',
                passenger: PassengerModel(id: 0, name: 'Loading Name', phone: '0123456789'),
                trip: RequestTripModel(
                  id: 0,
                  from: 'Loading From',
                  to: 'Loading To',
                  departureTime: '2026-05-13 17:01',
                  availableSeats: 1,
                ),
              ),
            );
          },
          childCount: itemCount,
        ),
      ),
    );
  }
}
