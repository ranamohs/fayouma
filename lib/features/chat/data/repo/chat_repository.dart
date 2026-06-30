import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fayouma/core/logger/talker.dart';
import 'package:fayouma/core/network/network.dart';

import '../message_model.dart';

abstract class ChatRepository {
  Future<void> sendMessage({
    required String messageContent,
    required String tripId,
    required String driverId,
    required String driverName,
    required String passengerId,
    required String passengerName,
    required String senderId,
    required String senderName,
    required String receiverId,
    required String receiverName,
  });

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages({
    required String tripId,
    required String driverId,
    required String passengerId,
  });
}

class ChatRepoImpl implements ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String getChatRoomId({
    required String tripId,
    required String driverId,
    required String passengerId,
  }) {
    return '${driverId}_$passengerId';
  }

  Future<void> createOrUpdateChatRoom({
    required String tripId,
    required String driverId,
    required String driverName,
    required String passengerId,
    required String passengerName,
    String? lastMessage,
    String? lastSenderId,
  }) async {
    final chatRoomId = getChatRoomId(
      tripId: tripId,
      driverId: driverId,
      passengerId: passengerId,
    );

    final chatRoomRef =
    _firestore.collection('trip_private_chats').doc(chatRoomId);

    final chatRoomSnapshot = await chatRoomRef.get();

    await chatRoomRef.set({
      'chat_room_id': chatRoomId,
      'trip_id': tripId,
      'last_trip_id': tripId,
      'driver_id': driverId,
      'driver_name': driverName,
      'passenger_id': passengerId,
      'passenger_name': passengerName,
      'participants': [driverId, passengerId],
      'last_message': lastMessage ?? '',
      'last_sender_id': lastSenderId,
      'unread_count_driver': chatRoomSnapshot.exists
          ? (chatRoomSnapshot.data()?['unread_count_driver'] ?? 0)
          : 0,
      'unread_count_passenger': chatRoomSnapshot.exists
          ? (chatRoomSnapshot.data()?['unread_count_passenger'] ?? 0)
          : 0,
      'updated_at': FieldValue.serverTimestamp(),
      if (!chatRoomSnapshot.exists) 'created_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> sendMessage({
    required String messageContent,
    required String tripId,
    required String driverId,
    required String driverName,
    required String passengerId,
    required String passengerName,
    required String senderId,
    required String senderName,
    required String receiverId,
    required String receiverName,
  }) async {
    final text = messageContent.trim();

    if (text.isEmpty) return;

    if (tripId.isEmpty ||
        driverId.isEmpty ||
        passengerId.isEmpty ||
        senderId.isEmpty ||
        receiverId.isEmpty) {
      MyTalker.instance.error(
        'Chat data is missing: tripId=$tripId, driverId=$driverId, passengerId=$passengerId, senderId=$senderId, receiverId=$receiverId',
      );
      return;
    }

    try {
      final chatRoomId = getChatRoomId(
        tripId: tripId,
        driverId: driverId,
        passengerId: passengerId,
      );

      final chatRoomRef =
      _firestore.collection('trip_private_chats').doc(chatRoomId);

      final chatRoomSnapshot = await chatRoomRef.get();

      final message = MessageModel(
        chatRoomId: chatRoomId,
        tripId: tripId,
        driverId: driverId,
        passengerId: passengerId,
        senderId: senderId,
        senderName: senderName,
        receiverId: receiverId,
        receiverName: receiverName,
        message: text,
        timestamp: Timestamp.now(),
        isRead: false,
      );

      final Map<String, dynamic> chatData = {
        'chat_room_id': chatRoomId,
        'trip_id': tripId,
        'last_trip_id': tripId,
        'driver_id': driverId,
        'driver_name': driverName,
        'passenger_id': passengerId,
        'passenger_name': passengerName,
        'participants': [driverId, passengerId],
        'last_message': text,
        'last_sender_id': senderId,
        'updated_at': FieldValue.serverTimestamp(),
        if (!chatRoomSnapshot.exists) 'created_at': FieldValue.serverTimestamp(),
      };

      if (receiverId == driverId) {
        chatData['unread_count_driver'] = FieldValue.increment(1);
        chatData['unread_count_passenger'] =
            chatRoomSnapshot.data()?['unread_count_passenger'] ?? 0;
      } else {
        chatData['unread_count_passenger'] = FieldValue.increment(1);
        chatData['unread_count_driver'] =
            chatRoomSnapshot.data()?['unread_count_driver'] ?? 0;
      }

      await chatRoomRef.set(chatData, SetOptions(merge: true));

      await chatRoomRef.collection('messages').add(message.toJson());

      // Send chat notification via backend
      try {
        await NetworkHelper.instance.post(
          endPoint: EndPoints.SEND_CHAT_NOTIFICATION,
          data: {
            'receiver_id': receiverId,
            'message': text,
            'sender_name': senderName,
            'trip_id': tripId,
            'driver_id': driverId,
            'driver_name': driverName,
            'passenger_id': passengerId,
            'passenger_name': passengerName,
          },
        );
        MyTalker.instance.info('Chat notification sent successfully to $receiverId');
      } catch (e) {
        MyTalker.instance.error('Error sending chat notification: $e');
      }

      MyTalker.instance.info(
        'Message sent successfully from $senderId to $receiverId in chat room $chatRoomId for trip $tripId',
      );
    } catch (e) {
      MyTalker.instance.error('Error sending message: $e');
      rethrow;
    }
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages({
    required String tripId,
    required String driverId,
    required String passengerId,
  }) {
    final chatRoomId = getChatRoomId(
      tripId: tripId,
      driverId: driverId,
      passengerId: passengerId,
    );

    MyTalker.instance.info('Opening chat room: $chatRoomId');

    return _firestore
        .collection('trip_private_chats')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getDriverChats({
    required String driverId,
  }) {
    return _firestore
        .collection('trip_private_chats')
        .where('driver_id', isEqualTo: driverId)
        .orderBy('updated_at', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getPassengerChats({
    required String passengerId,
  }) {
    return _firestore
        .collection('trip_private_chats')
        .where('passenger_id', isEqualTo: passengerId)
        .orderBy('updated_at', descending: true)
        .snapshots();
  }

  Stream<int> getUnreadChatsCount({
    required String currentUserId,
    required bool isDriver,
  }) {
    final stream = isDriver
        ? getDriverChats(driverId: currentUserId)
        : getPassengerChats(passengerId: currentUserId);

    return stream.map((snapshot) {
      int count = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final lastMessage = data['last_message']?.toString().trim() ?? '';
        if (lastMessage.isEmpty) continue;

        final unreadCount = isDriver
            ? data['unread_count_driver']
            : data['unread_count_passenger'];

        if (unreadCount is int && unreadCount > 0) {
          count += unreadCount;
        } else if (unreadCount is num && unreadCount > 0) {
          count += unreadCount.toInt();
        }
      }

      return count;
    });
  }

  Future<void> markMessagesAsRead({
    required String tripId,
    required String driverId,
    required String passengerId,
    required String currentUserId,
  }) async {
    final chatRoomId = getChatRoomId(
      tripId: tripId,
      driverId: driverId,
      passengerId: passengerId,
    );

    final chatRoomRef =
    _firestore.collection('trip_private_chats').doc(chatRoomId);

    final unreadMessages = await chatRoomRef
        .collection('messages')
        .where('receiver_id', isEqualTo: currentUserId)
        .where('is_read', isEqualTo: false)
        .get();

    final batch = _firestore.batch();

    for (final doc in unreadMessages.docs) {
      batch.update(doc.reference, {
        'is_read': true,
      });
    }

    if (currentUserId == driverId) {
      batch.set(
        chatRoomRef,
        {
          'unread_count_driver': 0,
        },
        SetOptions(merge: true),
      );
    } else {
      batch.set(
        chatRoomRef,
        {
          'unread_count_passenger': 0,
        },
        SetOptions(merge: true),
      );
    }

    await batch.commit();

    MyTalker.instance.info(
      'Messages marked as read for user $currentUserId in chat room $chatRoomId',
    );
  }
}