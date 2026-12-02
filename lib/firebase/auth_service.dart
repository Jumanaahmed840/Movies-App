import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:movie_app/firebase/user_database.dart';
import 'package:movie_app/models/user_model.dart';

class AuthService {
  final FirebaseAuth firebaseAuth;
  final UserDatabase _userDatabase;
  bool _googleInitialized = false;

  static const String _webClientId = '559781617843-n0m8a0jpg5e8fv96mginspuq65a2gs71.apps.googleusercontent.com';

  AuthService({FirebaseAuth? firebaseAuth, UserDatabase? userDatabase}): firebaseAuth = firebaseAuth ?? FirebaseAuth.instance, _userDatabase = userDatabase ?? UserDatabase();

  User? get currentUser => firebaseAuth.currentUser;

  Future<UserModel> createAccountWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
    required String phone,
    required int avatarIndex,
  }) async {
    final credential = await firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('User creation returned null');
    }
    await user.updateDisplayName(name.trim());
    final userModel = UserModel(
      uid: user.uid,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      avatarIndex: avatarIndex,
    );
    await _userDatabase.saveUser(userModel);
    return userModel;
  }

  Future<UserModel> loginAccountWithEmailAndPassword(
    String email,
    String password,
  ) async {
    final credential = await firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Login returned null user');
    }
    final stored = await _userDatabase.getUser(user.uid);
    return stored ??
        UserModel(
          uid: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? email.trim(),
        );
  }

  Future<UserModel?> signInWithGoogle() async {
    final user = await _authenticateGoogleUser();
    if (user == null) return null;
    return _userDatabase.saveUserIfAbsent(
      UserModel(
        uid: user.uid,
        name: user.displayName ?? '',
        email: user.email ?? '',
      ),
    );
  }

  Future<User?> _authenticateGoogleUser() async {
    if (kIsWeb) {
      final credential = await firebaseAuth.signInWithPopup(
        GoogleAuthProvider(),
      );
      return credential.user;
    }
    await _ensureGoogleInitialized();
    await _safeGoogleSignOut();
    try {
      final googleUser = await GoogleSignIn.instance.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null) {
        throw StateError('Missing Google ID token');
      }
      final userCredential = await firebaseAuth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      return userCredential.user;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'canceled' || e.code == 'web-context-canceled') return null;
      rethrow;
    }
  }

  Future<void> forgetPassword(String email) async {
    await firebaseAuth.sendPasswordResetEmail(email: email.trim());
  }

  Future<UserModel> getCurrentUserProfile() async {
    final user = _requireCurrentUser();
    final stored = await _userDatabase.getUser(user.uid);
    if (stored != null) return stored;
    final fallback = UserModel(
      uid: user.uid,
      name: user.displayName?.trim() ?? '',
      email: user.email?.trim() ?? '',
    );
    await _userDatabase.saveUser(fallback);
    return fallback;
  }

  Future<UserModel> updateProfile({
    required String name,
    required String phone,
    required int avatarIndex,
  }) async {
    final user = _requireCurrentUser();
    final trimmedName = name.trim();
    await user.updateDisplayName(trimmedName);
    final updated = UserModel(
      uid: user.uid,
      name: trimmedName,
      email: user.email?.trim() ?? '',
      phone: phone.trim(),
      avatarIndex: avatarIndex,
    );
    await _userDatabase.updateUser(updated);
    return updated;
  }

  Future<void> sendCurrentUserPasswordResetEmail() async {
    final email = _requireCurrentUser().email?.trim() ?? '';
    if (email.isEmpty) {
      throw FirebaseAuthException(code: 'invalid-email');
    }
    await forgetPassword(email);
  }

  Future<void> deleteAccount() async {
    final user = _requireCurrentUser();
    final backup = await _userDatabase.getUser(user.uid);
    await _userDatabase.deleteUser(user.uid);
    try {
      await user.delete();
    } catch (_) {
      if (backup != null) {
        await _userDatabase.saveUser(backup);
      }
      rethrow;
    }
    await _safeGoogleSignOut();
  }

  User _requireCurrentUser() {
    final user = firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    return user;
  }

  Future<void> signOut() async {
    await _safeGoogleSignOut();
    await firebaseAuth.signOut();
  }

  Future<void> _safeGoogleSignOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: _webClientId.isEmpty ? null : _webClientId,
    );
    _googleInitialized = true;
  }
}
