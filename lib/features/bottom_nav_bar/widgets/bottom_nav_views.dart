import 'package:flutter/material.dart';
import '../../customer.dart';
import '../../home/views/directory_map.dart';
import '../../home/views/home_view.dart';

class BottomNavViews extends StatelessWidget {
  const BottomNavViews({
    super.key,
    required this.currentIndex,
    required this.signedIn,
  });
  final int currentIndex;
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: currentIndex <= 1 ? 0 : MediaQuery.paddingOf(context).bottom,
      ),
      child: ValueListenableBuilder<int>(
        valueListenable: session,
        builder: (_, version, child) => IndexedStack(
          key: ValueKey(version),
          index: currentIndex,
          children: [
            const HomeView(),
            const DirectoryMap(),
            const SavedListings(planner: true),
            const SavedListings(planner: false),
            const Bookings(),
          ],
        ),
      ),
    );
  }
}
