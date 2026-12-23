import '../../../core/network/network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/app_colors.dart';
import 'package:fayouma/core/widgets/travel_scaffold.dart';
import '../../../../core/states/banner_shimmer_loading.dart';
import '../../banners/cubit/banner_cubit.dart';
import '../../banners/cubit/banner_state.dart';
import '../../banners/data/banner_model.dart';
import '../../categories/cubit/category_cubit.dart';
import '../../categories/cubit/category_state.dart';
import '../../categories/data/category_model.dart';
import '../../categories/widgets/category_shimmer_loading.dart';

import '../../customer.dart';
import 'directory_map.dart';
import '../widget/home_app_bar.dart';
import '../widget/home_search_bar.dart';
import '../widget/home_banner_section.dart';
import '../../categories/views/home_categories.dart';
import '../widget/home_recommended.dart';
import '../widget/home_trip_collections.dart';
import '../widget/home_upcoming_events.dart';


class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
 late Future<List<Json>> places; String? language;
 Future<List<Json>> loadPlaces() async {
   final rows = <Json>[];
   final code = language;
   for (int page = 1; ; page++) {
     final res = await NetworkHelper().get(endPoint:'/listings',withToken:false,
       language:code, params:{'page':page});
     rows.addAll((res.data['listings'] as List).cast<Json>());
     if (res.data['more'] != true || !mounted || language != code) return rows;
   }
 }
  void reload() {
    setState(() {
      places = loadPlaces();
    });
  }
 @override void didChangeDependencies(){super.didChangeDependencies();final code=Localizations.localeOf(context).languageCode;if(language!=code){language=code;places=loadPlaces();}}

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => BannerCubit()..fetchBanners()),
        BlocProvider(create: (context) => CategoryCubit()..fetchCategories()),
      ],
      child: TravelBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          drawer: const TravelDrawer(),
          body: SafeArea(
            bottom: false,
            child: BlocBuilder<BannerCubit, BannerState>(
              builder: (context, bannerState) {
                return RefreshIndicator(
                  color: AppColors.secondaryColor,
                  onRefresh: () async {
                    reload();await Future.wait([context.read<BannerCubit>().fetchBanners(),context.read<CategoryCubit>().fetchCategories(),places.then<void>((_) {},onError:(_){})]);
                  },
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      const SliverToBoxAdapter(child: HomeAppBar()),

                      const SliverToBoxAdapter(child: HomeSearchBar()),
                      SliverToBoxAdapter(child: FutureBuilder<List<Json>>(
                        future: places,
                        builder: (context, snapshot) {
                          final points = snapshot.data?.where((r) =>
                            r['latitude'] is num && r['longitude'] is num).toList() ?? <Json>[];
                          if (points.isEmpty) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
                            child: AspectRatio(aspectRatio: 1.5, child: FayoumAtlas(
                              points, preview: true, onOpen: (row) async {
                                final changed = await showPlace(context, row['id']);
                                if (mounted && changed == true) reload();
                              },
                            )),
                          );
                        },
                      )),

                      SliverToBoxAdapter(
                        child: BlocBuilder<BannerCubit, BannerState>(
                          builder: (context, state) {
                            if (state is BannerLoading) {
                              return const BannerShimmerLoading();
                            }
                            final banners = state is BannerLoaded ? state.banners : <BannerModel>[];
                            return HomeBannerSection(banners:banners,places:places);
                          },
                        ),
                      ),

                      SliverToBoxAdapter(
                        child: BlocBuilder<CategoryCubit, CategoryState>(
                          builder: (context, state) {
                            if (state is CategoryLoading) {
                              return const CategoryShimmerLoading();
                            }
                            final categories = state is CategoryLoaded
                                ? state.categories
                                : <CategoryModel>[];
                            return HomeCategories(categories: categories);
                          },
                        ),
                      ),

                      // const SliverToBoxAdapter(child: HomeStatsCard()),

                      SliverToBoxAdapter(child:HomeRecommended(data:places,reload:reload)),
                      SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                      const SliverToBoxAdapter(child: HomeTripCollections()),

                      SliverToBoxAdapter(child: SizedBox(height: 20.h)),


                      const SliverToBoxAdapter(child: HomeUpcomingEvents()),

                      SliverToBoxAdapter(child: SizedBox(height: 100.h)),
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
