import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseUserManager {
  FirebaseUserManager._();

  static final FirebaseUserManager instance = FirebaseUserManager._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveCurrentUser({
    required String userId,
    required String name,
    required String type,
    String? email,
    String? phone,
    String? avatar,
  }) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();

      await _firestore.collection('users').doc(userId).set({
        'id': userId,
        'name': name,
        'type': type,
        'email': email ?? '',
        'phone': phone ?? '',
        'avatar': avatar ?? '',
        'token': token ?? '',
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }
}