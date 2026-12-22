import 'package:fayouma/core/widgets/travel_scaffold.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/logger/talker.dart';
import 'package:fayouma/core/navigation/navigation.dart';

import 'data/repo/chat_repository.dart';

class UserListView extends StatefulWidget {
  const UserListView({super.key});

  @override
  State<UserListView> createState() => _UserListViewState();
}

class _UserListViewState extends State<UserListView> {
  final repo = ChatRepoImpl();

  String currentUserId = '';
  String currentUserName = '';
  String currentUserType = '';
  bool isLoading = true;

  bool get isDriver =>
      currentUserType == 'driver' || currentUserType == 'admin';

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    currentUserId =
        await Caching.instance!.readSecret(CachingKey.USER_ID) ?? '';

    currentUserName =
        await Caching.instance!.readSecret(CachingKey.USERNAME) ?? '';

    currentUserType = Caching.instance!.readString(CachingKey.USER_TYPE);

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  String _getUnreadText(Map<String, dynamic> data) {
    final unreadCount = isDriver
        ? data['unread_count_driver']
        : data['unread_count_passenger'];

    int count = 0;

    if (unreadCount is int) {
      count = unreadCount;
    } else if (unreadCount is num) {
      count = unreadCount.toInt();
    }

    if (count <= 0) return '';

    return count > 99 ? '99+' : count.toString();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return TravelScaffold(
        appBar: AppBar(title: const Text('محادثات')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (currentUserId.isEmpty) {
      return TravelScaffold(
        appBar: AppBar(title: const Text('محادثات')),
        body: const Center(
          child: Text('بيانات المستخدم غير موجودة'),
        ),
      );
    }

    return TravelScaffold(
      appBar: AppBar(
        title: const Text('محادثات'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: isDriver
            ? repo.getDriverChats(driverId: currentUserId)
            : repo.getPassengerChats(passengerId: currentUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          final chats = (snapshot.data?.docs ?? []).where((doc) {
            final data = doc.data();
            final lastMessage = data['last_message']?.toString().trim() ?? '';
            return lastMessage.isNotEmpty;
          }).toList();

          if (chats.isEmpty) {
            return const Center(
              child: Text('لا توجد محادثات بعد'),
            );
          }

          MyTalker.instance.info('Chats number: ${chats.length}');

          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final data = chats[index].data();

              final tripId = data['last_trip_id']?.toString() ??
                  data['trip_id']?.toString() ??
                  '';

              final driverId = data['driver_id']?.toString() ?? '';
              final driverName = data['driver_name']?.toString() ?? 'Driver';

              final passengerId = data['passenger_id']?.toString() ?? '';
              final passengerName =
                  data['passenger_name']?.toString() ?? 'Passenger';

              final lastMessage = data['last_message']?.toString() ?? '';

              final title = isDriver ? passengerName : driverName;

              final unreadText = _getUnreadText(data);

              return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: ListTile(
                      title: Text(title),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lastMessage.isEmpty ? 'ابدأ المحادثة' : lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (tripId.isNotEmpty)
                            Text(
                              ' رحلة رقم : $tripId',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                      leading: const CircleAvatar(
                        child: Icon(IconsaxPlusLinear.profile),
                      ),
                      trailing: unreadText.isEmpty
                          ? null
                          : Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          unreadText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onTap: () => NavigationHelper.navigateTo(
                        AppRoute.CHAT,
                        arguments: {
                          'tripId': tripId,
                          'driverId': driverId,
                          'driverName': driverName,
                          'passengerId': passengerId,
                          'passengerName': passengerName,
                          'currentUserId': currentUserId,
                          'currentUserName': currentUserName,
                          'userName': title,
                        },
                      ),
                    ),
                  )
                  );
              },
          );
        },
      ),
    );
  }
}