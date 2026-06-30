import 'dart:io';

import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/manager/notification/notification_manager.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:injectable/injectable.dart';

import '../logger/talker.dart';

part 'firebase_auth.dart';
part 'firebase_exceptions.dart';
part 'firebase_storage.dart';
part 'firebase_store.dart';

abstract class IFirebase
    implements IFirebaseAuth, IFirebaseStorage, IFirebaseStore {}

class FirebaseService implements IFirebase {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final FirebaseStorageService _storageService = FirebaseStorageService();
  final FirebaseStoreService _storeService = FirebaseStoreService();

  @override
  Future<User?> signInWithEmail(String email, String password) async {
    return await _authService.signInWithEmail(email, password);
  }

  @override
  Future<User?> signUpWithEmail(String email, String password) async {
    return await _authService.signUpWithEmail(email, password);
  }

  @override
  Future<void> signOut() async {
    await _authService.signOut();
  }

  @override
  Future<User?> getCurrentUser() async {
    return await _authService.getCurrentUser();
  }

  @override
  Future<String> uploadFile(String path, File file) async {
    return await _storageService.uploadFile(path, file);
  }

  @override
  Future<void> deleteFile(String path) async {
    await _storageService.deleteFile(path);
  }

  @override
  Future<ListResult> listFiles(String path) async {
    return await _storageService.listFiles(path);
  }

  @override
  Future<void> saveData(String collection, Map<String, dynamic> data,
      {String? docId}) async {
    await _storeService.saveData(collection, data);
  }

  @override
  Future<DocumentSnapshot> getData(String collection, String documentId) async {
    return await _storeService.getData(collection, documentId);
  }

  @override
  Future<void> updateData(
      String collection, String documentId, Map<String, dynamic> data) async {
    await _storeService.updateData(collection, documentId, data);
  }

  @override
  Future<void> deleteData(String collection, String documentId) async {
    await _storeService.deleteData(collection, documentId);
  }
}
