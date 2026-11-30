import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user.dart';

abstract interface class AuthService {
  CardMakerUser? getCurrentUser();

  Stream<CardMakerUser?> authStateChanges();

  Future<CardMakerUser> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<CardMakerUser> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();
  Future<void> signInGoogle();
  Future<void> resetPassword(String email);
  Future<void> setRememberSignIn(bool remember);

  Future<CardMakerUser> updateDisplayName(String fullName);
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth})
    : _auth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  static Future<void>? googleInitialization;
  @override
  Future<void> setRememberSignIn(bool remember) async {
    if (kIsWeb) {
      await _auth.setPersistence(
        remember ? Persistence.LOCAL : Persistence.SESSION,
      );
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    if (!_isValidEmail(email.trim())) {
      throw const AuthServiceException('Vui lòng nhập email hợp lệ trước.');
    }
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw AuthServiceException(_messageFor(error));
    }
  }

  @override
  Future<void> signInGoogle() async {
    try {
      if (kIsWeb) {
        await _auth.signInWithPopup(
          GoogleAuthProvider()
            ..setCustomParameters({'prompt': 'select_account'}),
        );
      } else {
        try {
          await (googleInitialization ??= GoogleSignIn.instance.initialize());
        } catch (_) {
          googleInitialization = null;
          rethrow;
        }
        final account = await GoogleSignIn.instance.authenticate();
        await _auth.signInWithCredential(
          GoogleAuthProvider.credential(
            idToken: account.authentication.idToken,
          ),
        );
      }
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return;
      throw AuthServiceException(
        'Google: ${error.code.name}. ${error.description ?? ""}',
      );
    } on FirebaseAuthException catch (error) {
      if ([
        'popup-closed-by-user',
        'cancelled-popup-request',
      ].contains(error.code)) {
        return;
      }
      throw AuthServiceException(
        'Google: ${error.code}. ${error.message ?? ""}',
      );
    }
  }

  @override
  CardMakerUser? getCurrentUser() {
    final user = _auth.currentUser;
    return user == null ? null : _toCardMakerUser(user);
  }

  @override
  Stream<CardMakerUser?> authStateChanges() => _auth.userChanges().map(
    (user) => user == null ? null : _toCardMakerUser(user),
  );

  @override
  Future<CardMakerUser> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final name = fullName.trim();
    final normalizedEmail = email.trim();
    if (name.isEmpty) {
      throw const AuthServiceException('Vui lòng nhập họ và tên.');
    }
    if (!_isValidEmail(normalizedEmail)) {
      throw const AuthServiceException('Email không hợp lệ.');
    }
    if (password.length < 8) {
      throw const AuthServiceException('Mật khẩu cần có ít nhất 8 ký tự.');
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthServiceException(
          'Không thể tạo tài khoản. Vui lòng thử lại.',
        );
      }
      await user.updateDisplayName(name);
      await user.reload();
      final updatedUser = _auth.currentUser;
      if (updatedUser == null) {
        throw const AuthServiceException(
          'Tài khoản đã tạo nhưng không thể tải thông tin người dùng.',
        );
      }
      return _toCardMakerUser(updatedUser);
    } on FirebaseAuthException catch (error) {
      throw AuthServiceException(_messageFor(error));
    }
  }

  @override
  Future<CardMakerUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();
    if (!_isValidEmail(normalizedEmail)) {
      throw const AuthServiceException('Email không hợp lệ.');
    }
    if (password.isEmpty) {
      throw const AuthServiceException('Vui lòng nhập mật khẩu.');
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthServiceException(
          'Không thể đăng nhập. Vui lòng thử lại.',
        );
      }
      return _toCardMakerUser(user);
    } on FirebaseAuthException catch (error) {
      throw AuthServiceException(_messageFor(error));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthServiceException(_messageFor(error));
    }
  }

  @override
  Future<CardMakerUser> updateDisplayName(String fullName) async {
    final name = fullName.trim();
    if (name.isEmpty) {
      throw const AuthServiceException('Họ và tên không được để trống.');
    }
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthServiceException('Phiên đăng nhập đã kết thúc.');
    }
    try {
      await user.updateDisplayName(name);
      await user.reload();
      final updatedUser = _auth.currentUser;
      if (updatedUser == null) {
        throw const AuthServiceException('Không thể tải lại hồ sơ người dùng.');
      }
      return _toCardMakerUser(updatedUser);
    } on FirebaseAuthException catch (error) {
      throw AuthServiceException(_messageFor(error));
    }
  }

  CardMakerUser _toCardMakerUser(User user) {
    final email = user.email ?? '';
    final displayName = user.displayName?.trim();
    final fallbackName = email.contains('@') ? email.split('@').first : '';
    return CardMakerUser(
      uid: user.uid,
      name: displayName == null || displayName.isEmpty
          ? (fallbackName.isEmpty ? 'Người dùng' : fallbackName)
          : displayName,
      email: email,
    );
  }

  bool _isValidEmail(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(value);

  String _messageFor(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Email này đã được sử dụng.';
      case 'weak-password':
        return 'Mật khẩu chưa đủ mạnh. Hãy dùng ít nhất 8 ký tự.';
      case 'invalid-email':
        return 'Email không hợp lệ.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không đúng.';
      case 'user-disabled':
        return 'Tài khoản này đã bị vô hiệu hóa.';
      case 'network-request-failed':
        return 'Không có kết nối mạng. Hãy kiểm tra Internet và thử lại.';
      case 'too-many-requests':
        return 'Bạn đã thử quá nhiều lần. Vui lòng đợi rồi thử lại.';
      case 'operation-not-allowed':
        return 'Đăng nhập Email/Password chưa được bật trong Firebase Console.';
      default:
        return 'Không thể xác thực lúc này. Vui lòng thử lại.';
    }
  }
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
