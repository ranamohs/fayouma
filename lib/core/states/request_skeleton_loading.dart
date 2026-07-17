import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';



class RequestSkeletonLoading extends StatelessWidget {
  final int itemCount;
  const RequestSkeletonLoading({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return SizedBox.shrink();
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
            return SizedBox.shrink();
          },
          childCount: itemCount,
        ),
      ),
    );
  }
}
