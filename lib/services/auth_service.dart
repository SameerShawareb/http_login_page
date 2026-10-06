import 'package:firebase_auth/firebase_auth.dart';
import 'token_storage.dart';

class AuthResult {
  final bool success;
  final String message;
  AuthResult({required this.success, this.message = ''});
}

class AuthService {
  final FirebaseAuth _auth;
  final TokenStorage _tokens;

  AuthService({FirebaseAuth? auth, TokenStorage? tokens})
      : _auth = auth ?? FirebaseAuth.instance,
        _tokens = tokens ?? TokenStorage();

  Future<AuthResult> register(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await _auth.signOut();
      return AuthResult(success: true);
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _message(e.code));
    }
  }

  Future<AuthResult> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      final token = await credential.user?.getIdToken();
      if (token != null) {
        await _tokens.save(token);
      }
      return AuthResult(success: true);
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _message(e.code));
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    await _tokens.clear();
  }

  String _message(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Email address is not valid.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Something went wrong. Try again.';
    }
  }
}