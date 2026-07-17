import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/features/chat/users_list_view.dart';
import 'package:flutter/material.dart';
import '../../contact_us/contact_us_view.dart';


import '../../home/views/home_view.dart';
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
 const HomeView(),
        const UserListView(),
        UserListView(),
        AccountView(),
      ],
    );
  }
}
