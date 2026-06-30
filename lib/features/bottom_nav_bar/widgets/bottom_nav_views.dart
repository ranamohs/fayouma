import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/features/chat/chat_view.dart';
import 'package:fayouma/features/chat/users_list_view.dart';
import 'package:flutter/material.dart';

import '../../client/home/views/client_home_view.dart';
import '../../client/trips/cubit/client_trip_cubit.dart';
import '../../client/trips/views/client_all_trips_view.dart';
import '../../contact_us/contact_us_view.dart';
import '../../driver/home/views/home_view.dart';
import '../../driver/trips/cubit/trip_cubit.dart';
import '../../driver/trips/views/all_trips_view.dart';
import '../../history/history_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


import '../../settings/views/account_view.dart';

class UnAuthorizedViews extends StatelessWidget {
  const UnAuthorizedViews({
    super.key,
    required this.currentIndex,
  });
  final int currentIndex;
  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: currentIndex,
      children: const [
        HomeView(),
        ContactUsView(),
      ],
    );
  }
}

class AuthorizedViews extends StatelessWidget {
  AuthorizedViews({
    super.key,
    required this.currentIndex,
  });
  final int currentIndex;
  final bool isClient = Caching.instance!.readString(CachingKey.USER_TYPE) == "user";

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: currentIndex,
      children: [
        isClient ? const ClientHomeView() : const HomeView(),
        // const UserListView(),
        isClient
            ? BlocProvider(
          create: (context) => ClientTripCubit(),
          child: const ClientAllTripsView(),
        )
            : BlocProvider(
          create: (context) => TripCubit(),
          child: const AllTripsView(),
        ),
        UserListView(),
        AccountView(),
      ],
    );
  }
}
