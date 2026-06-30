import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String? chatRoomId;
  final String? tripId;
  final String? driverId;
  final String? passengerId;
  final String? senderId;
  final String? senderName;
  final String? receiverId;
  final String? receiverName;
  final String? message;
  final Timestamp timestamp;
  final bool isRead;

  MessageModel({
    required this.chatRoomId,
    required this.tripId,
    required this.driverId,
    required this.passengerId,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'chat_room_id': chatRoomId,
      'trip_id': tripId,
      'driver_id': driverId,
      'passenger_id': passengerId,
      'sender_id': senderId,
      'sender_name': senderName,
      'receiver_id': receiverId,
      'receiver_name': receiverName,
      'message': message,
      'timestamp': timestamp,
      'is_read': isRead,
    };
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      chatRoomId: json['chat_room_id']?.toString(),
      tripId: json['trip_id']?.toString(),
      driverId: json['driver_id']?.toString(),
      passengerId: json['passenger_id']?.toString(),
      senderId: json['sender_id']?.toString(),
      senderName: json['sender_name']?.toString(),
      receiverId: json['receiver_id']?.toString(),
      receiverName: json['receiver_name']?.toString(),
      message: json['message']?.toString(),
      timestamp: json['timestamp'] is Timestamp
          ? json['timestamp']
          : Timestamp.now(),
      isRead: json['is_read'] == true,
    );
  }
}