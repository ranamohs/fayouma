import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/states/empty_widget.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/states/home_shimmer_loading.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import '../../../../core/resources/app_colors.dart';
import '../../../../core/resources/images.dart';
import '../../../../core/states/banner_shimmer_loading.dart';
import '../../../../core/states/request_skeleton_loading.dart';
import '../../banners/cubit/banner_cubit.dart';
import '../../banners/cubit/banner_state.dart';
import '../cubit/home_cubit/home_cubit.dart';
import '../cubit/home_cubit/home_state.dart';
import '../widget/daily_trip_banner.dart';
import '../widget/home_drawer.dart';
import '../widget/home_header.dart';
import '../widget/trip_type_tabs.dart';
import '../widget/upcoming_trip_item.dart';


class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => BannerCubit()..fetchBanners()),
        BlocProvider(create: (context) => HomeCubit()..fetchHomeData()),
      ],
      child: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppImages.pngs.homeBg),
            fit: BoxFit.cover,
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          drawer: const HomeDrawer(),
          body: SafeArea(
            child: BlocBuilder<BannerCubit, BannerState>(
              builder: (context, state) {
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<BannerCubit>().fetchBanners();
                    context.read<HomeCubit>().fetchHomeData();
                  },
                  child: CustomScrollView(
                    slivers: [
                      const SliverToBoxAdapter(child: HomeHeader()),
                      SliverToBoxAdapter(
                        child: BlocBuilder<BannerCubit, BannerState>(
                          builder: (context, bannerState) {
                            if (bannerState is BannerLoading) {
                              return const BannerShimmerLoading();
                            }
                            return DailyTripBanner(
                              banners: bannerState is BannerLoaded ? bannerState.banners : [],
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(

                        child:  Padding(
                          padding:  EdgeInsets.symmetric(horizontal: 16.w),
                          child: Text(
                            AppLocalizations.of(context)!.upcoming_trips,
                            style: AppStyles.styleBold14(context).copyWith(color: Colors.black),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: TripTypeTabs(
                          selectedIndex: _selectedTabIndex,
                          onTabSelected: (index) {
                            setState(() {
                              _selectedTabIndex = index;
                            });
                          },
                        ),
                      ),
                      BlocBuilder<HomeCubit, HomeState>(
                        builder: (context, state) {
                          if (state is HomeLoading) {
                            return const HomeShimmerLoading();
                          } else if (state is HomeLoaded) {
                            final trips = _selectedTabIndex == 0
                                ? state.homeData.today
                                : _selectedTabIndex == 1
                                ? state.homeData.tomorrow
                                : state.homeData.other;

                            if (trips.isEmpty) {
                              return SliverToBoxAdapter(
                                child: EmptyWidget(
                                  title: AppLocalizations.of(context)!.no_trips_found,
                                  subtitle: AppLocalizations.of(context)!.location_service_desc,
                                ),
                              );
                            }

                            return SliverList(
                              delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                  return UpcomingTripItem(
                                    trip: trips[index],
                                    bgColor: AppColors.babyBlue,
                                  );
                                },
                                childCount: trips.length,
                              ),
                            );
                          } else if (state is HomeError) {
                            return SliverToBoxAdapter(
                              child: Center(child: Text(state.message)),
                            );
                          }
                          return const SliverToBoxAdapter(child: SizedBox.shrink());
                        },
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.requests,
                                style: AppStyles.styleBold14(context).copyWith(color: Colors.black),
                              ),
                              InkWell(
                                onTap: () {
                                  NavigationHelper.navigateTo(AppRoute.PASSENGER_REQUESTS);
                                },
                                child: Text(
                                  AppLocalizations.of(context)!.more,
                                  style: AppStyles.styleBold14(context).copyWith(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      BlocBuilder<HomeCubit, HomeState>(
                        builder: (context, state) {
                          if (state is HomeLoading) {
                            return const SliverRequestSkeletonLoading(itemCount: 1);
                          } else if (state is HomeLoaded) {
                            if (state.passengerRequests.isNotEmpty) {
                              return SliverList(
                                delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                    return SizedBox();
                                  },
                                  childCount: 1,
                                ),
                              );
                            } else {
                              return SliverToBoxAdapter(
                                child: EmptyWidget(
                                  image: AppImages.svgs.emptyRequests,
                                  title: AppLocalizations.of(context)!.no_requests,
                                ),
                              );
                            }
                          }
                          return const SliverToBoxAdapter(child: SizedBox.shrink());
                        },
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
