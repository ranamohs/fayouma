part of 'firebase.dart';

abstract class IFirebaseAuth {
  Future<User?> signInWithEmail(String email, String password);
  Future<User?> signUpWithEmail(String email, String password);
  Future<void> signOut();
  Future<User?> getCurrentUser();
}

@Injectable(as: IFirebaseAuth)
class FirebaseAuthService implements IFirebaseAuth {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  @override
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      UserCredential userCredential =
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      MyTalker.instance.info('User signed in: ${userCredential.user?.uid}');
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      MyTalker.instance.error('Failed to sign in: ${e.code}', error: e);
      switch (e.code) {
        case 'user-not-found':
          throw AuthException('No user found for that email.');
        case 'wrong-password':
          throw AuthException('Incorrect password.');
        case 'invalid-email':
          throw AuthException('The email address is invalid.');
        default:
          throw AuthException('Authentication failed. Please try again.');
      }
    } catch (e) {
      MyTalker.instance
          .error('Unexpected error during sign in: ${e.toString()}', error: e);
      throw AuthException("Unexpected error occurred. Please try again.");
    }
  }

  @override
  Future<User?> signUpWithEmail(String email, String password) async {
    try {
      UserCredential userCredential =
      await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      MyTalker.instance.info('User signed up: ${userCredential.user?.uid}');
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      MyTalker.instance.error('Failed to sign up: ${e.code}', error: e);
      switch (e.code) {
        case 'email-already-in-use':
          throw AuthException('The email address is already in use.');
        case 'invalid-email':
          throw AuthException('The email address is invalid.');
        case 'weak-password':
          throw AuthException('The password is too weak.');
        default:
          throw AuthException('Failed to sign up. Please try again.');
      }
    } catch (e) {
      MyTalker.instance
          .error('Unexpected error during sign up: ${e.toString()}', error: e);
      throw AuthException("Unexpected error occurred. Please try again.");
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
      MyTalker.instance.info('User signed out');
    } on FirebaseAuthException catch (e) {
      MyTalker.instance.error('Failed to sign out: ${e.code}', error: e);
      throw AuthException('Failed to sign out. Please try again.');
    } catch (e) {
      MyTalker.instance
          .error('Unexpected error during sign out: ${e.toString()}', error: e);
      throw AuthException("Unexpected error occurred during sign out.");
    }
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      User? currentUser = _firebaseAuth.currentUser;
      if (currentUser != null) {
        MyTalker.instance.info('Current user: ${currentUser.uid}');
      }
      return currentUser;
    } catch (e) {
      MyTalker.instance
          .error('Failed to get current user: ${e.toString()}', error: e);
      return null;
    }
  }
}
