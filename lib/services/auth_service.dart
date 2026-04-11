import 'package:firebase_auth/firebase_auth.dart';
import '../screens/forgot_password_screen.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// đăng ký
  Future<void> signUp(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// đăng nhập
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// reset password
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// delete account
  Future<void> deleteAccount() async {
    await _auth.currentUser?.delete();
  }
}
