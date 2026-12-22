import 'package:fayouma/core/widgets/travel_scaffold.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/features/chat/widgets/widgets.dart';

import '../../core/resources/app_colors.dart';
import '../../core/resources/app_styles.dart';
import 'data/message_model.dart';
import 'data/repo/chat_repository.dart';

class ChatView extends StatefulWidget {
  const ChatView({
    super.key,
    this.userId,
    this.userName,
    this.tripId,
    this.driverId,
    this.driverName,
    this.passengerId,
    this.passengerName,
    this.currentUserId,
    this.currentUserName,
  });

  final String? userId;
  final String? userName;

  final String? tripId;
  final String? driverId;
  final String? driverName;
  final String? passengerId;
  final String? passengerName;
  final String? currentUserId;
  final String? currentUserName;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final chat = ChatRepoImpl();
  final ScrollController _scrollController = ScrollController();

  String tripId = '';
  String driverId = '';
  String driverName = '';
  String passengerId = '';
  String passengerName = '';
  String senderId = '';
  String senderName = '';
  String receiverId = '';
  String receiverName = '';

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _initChatData();
  }

  Future<void> _initChatData() async {
    final currentUserType =
    Caching.instance!.readString(CachingKey.USER_TYPE);

    final cachedUserId =
        await Caching.instance!.readSecret(CachingKey.USER_ID) ?? '';

    final cachedUserName =
        await Caching.instance!.readSecret(CachingKey.USERNAME) ?? '';

    senderId = widget.currentUserId ?? cachedUserId;
    senderName = widget.currentUserName ?? cachedUserName;

    tripId = widget.tripId ?? '';

    final isDriver =
        currentUserType == 'driver' || currentUserType == 'admin';

    if (isDriver) {
      driverId = widget.driverId ?? senderId;
      driverName = widget.driverName ?? senderName;

      passengerId = widget.passengerId ?? widget.userId ?? '';
      passengerName = widget.passengerName ?? widget.userName ?? '';

      receiverId = passengerId;
      receiverName = passengerName;
    } else {
      passengerId = widget.passengerId ?? senderId;
      passengerName = widget.passengerName ?? senderName;

      driverId = widget.driverId ?? widget.userId ?? '';
      driverName = widget.driverName ?? widget.userName ?? '';

      receiverId = driverId;
      receiverName = driverName;
    }

    if (tripId.isEmpty) {
      errorMessage = 'Trip ID is missing';
    } else if (senderId.isEmpty) {
      errorMessage = 'Current user ID is missing';
    } else if (driverId.isEmpty) {
      errorMessage = 'Driver ID is missing';
    } else if (passengerId.isEmpty) {
      errorMessage = 'Passenger ID is missing';
    } else if (receiverId.isEmpty) {
      errorMessage = 'Receiver ID is missing';
    } else {

      await chat.markMessagesAsRead(
        tripId: tripId,
        driverId: driverId,
        passengerId: passengerId,
        currentUserId: senderId,
      );
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  String get appBarTitle {
    if (receiverName.isNotEmpty) return receiverName;
    if (widget.userName != null && widget.userName!.isNotEmpty) {
      return widget.userName!;
    }
    return 'محادثة';
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return TravelScaffold(
        appBar: AppBar(title: const Text('محادثة')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null) {
      return TravelScaffold(
        appBar: AppBar(title: const Text('محادثة')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              errorMessage!,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return TravelScaffold(
      appBar: AppBar(title: Text(appBarTitle , style: AppStyles.styleBold16(context).copyWith(
        color: AppColors.primaryColor,
      ),)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: chat.getMessages(
                tripId: tripId,
                driverId: driverId,
                passengerId: passengerId,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(snapshot.error.toString()),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('لا توجد رسائل بعد'));
                }

                final messages = snapshot.data!.docs.map((doc) {
                  return MessageModel.fromJson(doc.data());
                }).toList();

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _scrollToBottom();
                });

                return GestureDetector(
                  onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                  child: ListView.builder(
                    controller: _scrollController,
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final currentMessage = messages[index];

                      final previousMessage = index < messages.length - 1
                          ? messages[index + 1]
                          : null;

                      final isCurrentUser =
                          currentMessage.senderId == senderId;

                      bool showDate = false;

                      if (previousMessage == null ||
                          currentMessage.timestamp.toDate().day !=
                              previousMessage.timestamp.toDate().day ||
                          currentMessage.timestamp.toDate().month !=
                              previousMessage.timestamp.toDate().month ||
                          currentMessage.timestamp.toDate().year !=
                              previousMessage.timestamp.toDate().year) {
                        showDate = true;
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showDate)
                            ChatDate(timestamp: currentMessage.timestamp),
                          MessageBubble(
                            message: currentMessage.message ?? '',
                            isCurrentUser: isCurrentUser,
                            timestamp: currentMessage.timestamp.toDate(),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
          MessageInput(
            chat: chat,
            tripId: tripId,
            driverId: driverId,
            driverName: driverName,
            passengerId: passengerId,
            passengerName: passengerName,
            senderId: senderId,
            senderName: senderName,
            receiverId: receiverId,
            receiverName: receiverName,
            onMessageSent: _scrollToBottom,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}