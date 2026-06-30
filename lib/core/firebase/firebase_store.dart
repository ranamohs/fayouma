part of 'firebase.dart';

abstract class IFirebaseStore {
  Future<void> saveData(String collection, Map<String, dynamic> data,
      {String? docId});
  Future<DocumentSnapshot> getData(String collection, String documentId);
  Future<void> updateData(
      String collection, String documentId, Map<String, dynamic> data);
  Future<void> deleteData(String collection, String documentId);
}

@Injectable(as: IFirebaseStore)
class FirebaseStoreService implements IFirebaseStore {
  final FirebaseFirestore _fireStore = FirebaseFirestore.instance;

  @override
  Future<void> saveData(String collection, Map<String, dynamic> data,
      {String? docId}) async {
    try {
      if (docId != null) {
        await _fireStore.collection(collection).doc(docId).set(data);
      } else {
        await _fireStore.collection(collection).add(data);
      }
      MyTalker.instance
          .info('Data saved successfully in collection: $collection');
    } on FirebaseException catch (e) {
      MyTalker.instance
          .error('Firebase error during save: ${e.message}', error: e);
      throw FirestoreException('Failed to save data: ${e.message}');
    } catch (e) {
      MyTalker.instance
          .error('Unexpected error during save: ${e.toString()}', error: e);
      throw FirestoreException(e.toString());
    }
  }

  @override
  Future<DocumentSnapshot> getData(String collection, String documentId) async {
    try {
      DocumentSnapshot document =
          await _fireStore.collection(collection).doc(documentId).get();
      if (!document.exists) {
        throw FirestoreException(
            "Document with ID $documentId does not exist in $collection.");
      }
      MyTalker.instance.info(
          'Data retrieved successfully from collection: $collection, document ID: $documentId');
      return document;
    } on FirebaseException catch (e) {
      MyTalker.instance
          .error('Firebase error during get: ${e.message}', error: e);
      throw FirestoreException('Failed to retrieve data: ${e.message}');
    } catch (e) {
      MyTalker.instance
          .error('Unexpected error during get: ${e.toString()}', error: e);
      throw FirestoreException(
          "Unexpected error occurred during data retrieval.");
    }
  }

  @override
  Future<void> updateData(
      String collection, String documentId, Map<String, dynamic> data) async {
    try {
      await _fireStore.collection(collection).doc(documentId).update(data);
      MyTalker.instance.info(
          'Data updated successfully in collection: $collection, document ID: $documentId');
    } on FirebaseException catch (e) {
      MyTalker.instance
          .error('Firebase error during update: ${e.message}', error: e);
      throw FirestoreException('Failed to update data: ${e.message}');
    } catch (e) {
      MyTalker.instance
          .error('Unexpected error during update: ${e.toString()}', error: e);
      throw FirestoreException("Unexpected error occurred during data update.");
    }
  }

  @override
  Future<void> deleteData(String collection, String documentId) async {
    try {
      await _fireStore.collection(collection).doc(documentId).delete();
      MyTalker.instance.info(
          'Data deleted successfully from collection: $collection, document ID: $documentId');
    } on FirebaseException catch (e) {
      MyTalker.instance
          .error('Firebase error during delete: ${e.message}', error: e);
      throw FirestoreException('Failed to delete data: ${e.message}');
    } catch (e) {
      MyTalker.instance
          .error('Unexpected error during delete: ${e.toString()}', error: e);
      throw FirestoreException(
          "Unexpected error occurred during data deletion.");
    }
  }
}
