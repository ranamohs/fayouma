import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/features/chat/data/repo/chat_repository.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../../core/caching/caching.dart';
import '../../../core/resources/app_colors.dart';
import '../cubit/navigation_cubit.dart';

class UnAuthorizedBottomNavBar extends StatelessWidget {
  const UnAuthorizedBottomNavBar({
    super.key,
    required this.currentIndex,
  });

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      onTap: (index) => context.read<NavigationCubit>().updateIndex(index),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(IconsaxPlusBold.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(IconsaxPlusLinear.message),
          label: 'Contact Us',
        ),
      ],
    );
  }
}

class AuthorizedBottomNavBar extends StatefulWidget {
  const AuthorizedBottomNavBar({
    super.key,
    required this.currentIndex,
  });

  final int currentIndex;

  @override
  State<AuthorizedBottomNavBar> createState() => _AuthorizedBottomNavBarState();
}

class _AuthorizedBottomNavBarState extends State<AuthorizedBottomNavBar> {
  final ChatRepoImpl chatRepo = ChatRepoImpl();

  String currentUserId = '';
  String currentUserType = '';
  bool isLoadingUser = true;

  bool get isClient => currentUserType == 'user';

  bool get isDriver => currentUserType == 'driver' || currentUserType == 'admin';

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    currentUserId =
        await Caching.instance!.readSecret(CachingKey.USER_ID) ?? '';

    currentUserType =
        Caching.instance!.readString(CachingKey.USER_TYPE);

    if (mounted) {
      setState(() {
        isLoadingUser = false;
      });
    }
  }

  Widget _chatIconWithBadge({
    required IconData icon,
    required bool selected,
  }) {
    if (isLoadingUser || currentUserId.isEmpty) {
      return Icon(icon);
    }

    return StreamBuilder<int>(
      stream: chatRepo.getUnreadChatsCount(
        currentUserId: currentUserId,
        isDriver: isDriver,
      ),
      builder: (context, snapshot) {
        final unreadCount = snapshot.data ?? 0;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon),
            if (unreadCount > 0)
              Positioned(
                top: -7,
                right: -9,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: unreadCount > 9 ? 5.w : 4.w,
                    vertical: 2.h,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: BoxConstraints(
                    minWidth: 16.w,
                    minHeight: 16.w,
                  ),
                  child: Center(
                    child: Text(
                      unreadCount > 99 ? '99+' : unreadCount.toString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9.sp,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: widget.currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 0,
        selectedItemColor: Colors.black,
        unselectedItemColor: AppColors.primaryColor,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12.sp,
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 12.sp,
        ),
        onTap: (index) => context.read<NavigationCubit>().updateIndex(index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            label: AppLocalizations.of(context)!.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(IconsaxPlusLinear.location),
            label: isClient
                ? AppLocalizations.of(context)!.my_Bookings
                : AppLocalizations.of(context)!.my_rides,
          ),
          BottomNavigationBarItem(
            icon: _chatIconWithBadge(
              icon: IconsaxPlusLinear.messages_2,
              selected: widget.currentIndex == 2,
            ),
            label: AppLocalizations.of(context)!.chat,
          ),
          BottomNavigationBarItem(
            icon: const Icon(IconsaxPlusLinear.profile),
            label: AppLocalizations.of(context)!.account,
          ),
        ],
      ),
    );
  }
}