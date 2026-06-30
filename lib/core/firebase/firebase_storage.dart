part of 'firebase.dart';

abstract class IFirebaseStorage {
  Future<String> uploadFile(String path, File file);
  Future<void> deleteFile(String path);
  Future<ListResult> listFiles(String path);
}

@Injectable(as: IFirebaseStorage)
class FirebaseStorageService implements IFirebaseStorage {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  Future<String> uploadFile(String path, File file) async {
    try {
      MyTalker.instance.info('Starting file upload: $path');
      Reference ref = _storage.ref().child(path);
      UploadTask uploadTask = ref.putFile(file);
      TaskSnapshot snapshot = await uploadTask;
      String downloadURL = await snapshot.ref.getDownloadURL();
      MyTalker.instance.info('File uploaded successfully: $downloadURL');
      return downloadURL;
    } on FirebaseException catch (e) {
      MyTalker.instance
          .error('Firebase error during upload: ${e.message}', error: e);
      throw StorageException('Failed to upload file: ${e.message}');
    } catch (e) {
      MyTalker.instance.error(
          'Unexpected error during file upload: ${e.toString()}',
          error: e);
      throw StorageException("Unexpected error occurred during file upload.");
    }
  }

  @override
  Future<void> deleteFile(String path) async {
    try {
      MyTalker.instance.info('Starting file deletion: $path');
      Reference ref = _storage.ref().child(path);
      await ref.delete();
      MyTalker.instance.info('File deleted successfully: $path');
    } on FirebaseException catch (e) {
      MyTalker.instance
          .error('Firebase error during delete: ${e.message}', error: e);
      throw StorageException('Failed to delete file: ${e.message}');
    } catch (e) {
      MyTalker.instance.error(
          'Unexpected error during file deletion: ${e.toString()}',
          error: e);
      throw StorageException("Unexpected error occurred during file deletion.");
    }
  }

  @override
  Future<ListResult> listFiles(String path) async {
    try {
      MyTalker.instance.info('Listing files for path: $path');
      Reference ref = _storage.ref().child(path);
      ListResult result = await ref.listAll();
      MyTalker.instance.info('Files listed successfully for path: $path');
      return result;
    } on FirebaseException catch (e) {
      MyTalker.instance
          .error('Firebase error during file listing: ${e.message}', error: e);
      throw StorageException('Failed to list files: ${e.message}');
    } catch (e) {
      MyTalker.instance.error(
          'Unexpected error during file listing: ${e.toString()}',
          error: e);
      throw StorageException("Unexpected error occurred during file listing.");
    }
  }
}
