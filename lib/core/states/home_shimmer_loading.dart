import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';


class HomeShimmerLoading extends StatelessWidget {
  const HomeShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer.sliver(
      enabled: true,
      child: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            return SizedBox.shrink();
          },
          childCount: 2,
        ),
      ),
    );
  }
}
