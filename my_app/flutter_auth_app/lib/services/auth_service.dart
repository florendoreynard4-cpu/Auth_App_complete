import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FlutterSecureStorage _storage = FlutterSecureStorage();

  // Register new user and send verification email
  Future<String?> register(String email, String password) async {
    try {
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await userCred.user?.sendEmailVerification();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Login user and check email verification
  Future<String?> login(String email, String password) async {
    try {
      UserCredential userCred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (userCred.user?.emailVerified ?? false) {
        await _storage.write(key: 'uid', value: userCred.user?.uid);
        return null;
      } else {
        return 'Please verify your email before logging in.';
      }
    } catch (e) {
      return e.toString();
    }
  }

  // Logout user and clear local storage
  Future<void> logout() async {
    await _auth.signOut();
    await _storage.delete(key: 'uid');
  }

  // Send password reset email
  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Check if user is logged in (Remember Me)
  Future<bool> isLoggedIn() async {
    String? uid = await _storage.read(key: 'uid');
    return uid != null;
  }

  // Get current user object
  User? get currentUser => _auth.currentUser;
}