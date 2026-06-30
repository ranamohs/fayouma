import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/states/banner_shimmer_loading.dart';
import 'package:fayouma/features/banners/cubit/banner_cubit.dart';
import 'package:fayouma/features/banners/cubit/banner_state.dart';
import 'package:fayouma/features/driver/home/widget/daily_trip_banner.dart';
import 'package:fayouma/features/driver/home/widget/home_drawer.dart';
import 'package:fayouma/features/driver/home/widget/home_header.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_cubit.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_state.dart';
import 'package:fayouma/features/driver/trips/cubit/trip_cubit.dart';
import 'package:fayouma/core/states/empty_widget.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/helper/dumy_list.dart';
import '../cubit/discounted_trip_cubit.dart';
import '../cubit/discounted_trip_state.dart';
import '../widgets/another_trips_section.dart';
import '../widgets/discounted_trips_section.dart';
import '../widgets/where_to_search_field.dart';
import '../../trips/widgets/trip_setting_grid_card.dart';

class ClientHomeView extends StatelessWidget {
  const ClientHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => BannerCubit()..fetchBanners()),
        BlocProvider(create: (context) => TripCubit()..fetchTripSettings()),
        BlocProvider(create: (context) => ClientTripCubit()..fetchAllTrips()),
        BlocProvider(create: (context) => DiscountedTripCubit()..fetchDiscountedTrips()),
      ],
      child: Builder(
          builder: (context) {
            return Scaffold(
              backgroundColor: AppColors.scaffold,
              drawer: const HomeDrawer(),
              body: SafeArea(
                child: RefreshIndicator(
                  onRefresh: () async {
                    context.read<BannerCubit>().fetchBanners();
                    context.read<TripCubit>().fetchTripSettings();
                    context.read<ClientTripCubit>().fetchAllTrips();
                    context.read<DiscountedTripCubit>().fetchDiscountedTrips();
                  },
                  child: CustomScrollView(
                    slivers: [
                      const SliverToBoxAdapter(child: HomeHeader()),
                      SliverToBoxAdapter(
                        child: WhereToSearchField(
                          onTap: () {
                            NavigationHelper.navigateTo(AppRoute.SEARCH_TRIPS);
                          },
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: BlocBuilder<BannerCubit, BannerState>(
                          builder: (context, state) {
                            if (state is BannerLoading) {
                              return const BannerShimmerLoading();
                            }
                            return DailyTripBanner(
                              banners: state is BannerLoaded ? state.banners : [],
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                      SliverToBoxAdapter(
                        child: BlocBuilder<TripCubit, TripState>(
                          builder: (context, state) {
                            final isLoading = state is TripSettingsLoading;
                            final settings = state is TripSettingsLoaded
                                ? state.tripSettings.take(2).toList()
                                : getDummySettings();

                            if (state is TripSettingsError) {
                              return Center(child: Text(state.message));
                            }

                            return Skeletonizer(
                              enabled: isLoading,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              language.trips_price,
                                              style: AppStyles.styleBold16(context).copyWith(color: Colors.black),
                                            ),
                                            Text(
                                              language.intercity_trips_desc,
                                              style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                        TextButton(
                                          onPressed: isLoading ? null : () {
                                            NavigationHelper.navigateTo(
                                              AppRoute.ALL_TRIP_SETTINGS,
                                              arguments: state is TripSettingsLoaded ? state.tripSettings : [],
                                            );
                                          },
                                          child: Text(
                                            language.all,
                                            style: AppStyles.styleSemiBold12(context).copyWith(color: AppColors.primaryColor),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                                    child: GridView.builder(
                                      shrinkWrap: true,
                                      padding: EdgeInsets.zero,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: settings.length,
                                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 12.w,
                                        mainAxisSpacing: 12.h,
                                        mainAxisExtent: 135.h,
                                      ),
                                      itemBuilder: (context, index) {
                                        return TripSettingGridCard(trip: settings[index]);
                                      },
                                    ),
                                  ),
                                  SizedBox(height: 24.h),
                                  BlocBuilder<ClientTripCubit, ClientTripState>(
                                    builder: (context, clientTripState) {
                                      final isTripsLoading = clientTripState is ClientTripLoading;
                                      final trips = clientTripState is ClientTripLoaded
                                          ? clientTripState.trips
                                          : getDummyTrips();

                                      return Skeletonizer(
                                        enabled: isTripsLoading,
                                        child: AnotherTripsSection(
                                          settings: trips,
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 24.h),
                                  BlocBuilder<DiscountedTripCubit, DiscountedTripState>(
                                    builder: (context, state) {
                                      final isLoading = state is DiscountedTripLoading;
                                      final trips = state is DiscountedTripLoaded
                                          ? state.trips
                                          : getDummyTrips();

                                      if (state is DiscountedTripLoaded && state.trips.isEmpty) {
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                                              child: Text(
                                                language.discounted_trips,
                                                style: AppStyles.styleBold16(context).copyWith(color: Colors.black),
                                              ),
                                            ),
                                            Center(
                                              child: EmptyWidget(
                                                title: language.discounted_trips,
                                                subtitle: language.no_trips_found,
                                              ),
                                            ),
                                          ],
                                        );
                                      }

                                      return Skeletonizer(
                                        enabled: isLoading,
                                        child: DiscountedTripsSection(
                                          trips: trips,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                    ],
                  ),
                ),
              ),
            );
          }
      ),
    );
  }

}
