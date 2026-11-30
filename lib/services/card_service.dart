import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/card_model.dart';

class CardServiceException implements Exception {
  const CardServiceException(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract interface class CardRepository {
  Stream<List<CardModel>> getUserCards();
  Future<String> createCard(CardModel card);
  Future<void> updateCard(CardModel card);
  Future<void> deleteCard(String id);
}

class CardService implements CardRepository {
  CardService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  CollectionReference<Map<String, dynamic>> get _cards =>
      _firestore.collection('cards');

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const CardServiceException('Vui lòng đăng nhập để lưu thiệp.');
    }
    return uid;
  }

  @override
  Stream<List<CardModel>> getUserCards() {
    final firebaseUser = _auth.currentUser;
    final uid = firebaseUser?.uid;
    debugPrint('Current UID: $uid');
    if (uid == null || uid.isEmpty) {
      final error = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unauthenticated',
        message: 'FirebaseAuth.instance.currentUser is null or has no UID.',
      );
      debugPrint('Firestore error: $error');
      return Stream<List<CardModel>>.error(error, StackTrace.current);
    }

    debugPrint('Firestore cards query: userId == $uid, updatedAt DESC');
    return _cards
        .where('userId', isEqualTo: uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            try {
              return CardModel.fromFirestore(doc.id, doc.data());
            } catch (error, stackTrace) {
              debugPrint(
                'Firestore document deserialize error (${doc.id}): $error',
              );
              debugPrintStack(stackTrace: stackTrace);
              Error.throwWithStackTrace(error, stackTrace);
            }
          }).toList();
        });
  }

  Future<CardModel?> getCard(String id) async {
    final doc = await _cards.doc(id).get();
    if (!doc.exists || doc.data()?['userId'] != _uid) return null;
    return CardModel.fromFirestore(doc.id, doc.data()!);
  }

  @override
  Future<String> createCard(CardModel card) async {
    final doc = _cards.doc();
    await _writeDocument(doc, card.copyWith(id: doc.id), isCreate: true);
    return doc.id;
  }

  @override
  Future<void> updateCard(CardModel card) async {
    if (card.id.isEmpty) {
      throw const CardServiceException('Thiếu mã thiệp cần cập nhật.');
    }
    await _writeDocument(_cards.doc(card.id), card);
  }

  Future<void> _writeDocument(
    DocumentReference<Map<String, dynamic>> doc,
    CardModel card, {
    bool isCreate = false,
  }) async {
    final data = card.toFirestore()..['userId'] = _uid;
    debugPrint('Firestore write userId: ${data['userId']}');
    final encodedSize = utf8.encode(jsonEncode(_jsonSafe(data))).length;
    if (encodedSize > 850000) {
      throw const CardServiceException(
        'Thiệp có ảnh quá lớn để lưu trực tiếp. Hãy chọn ảnh nhỏ hơn rồi thử lại.',
      );
    }
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();
      if (isCreate) {
        data['createdAt'] = FieldValue.serverTimestamp();
        await doc.set(data);
      } else {
        // Keep the original server timestamp (including sub-millisecond
        // precision) intact so the immutable-createdAt security rule passes.
        data.remove('createdAt');
        await doc.update(data);
      }
    } on FirebaseException catch (error) {
      debugPrint(
        'Firestore write error: code=${error.code}, message=${error.message}',
      );
      throw CardServiceException(_messageFor(error));
    }
  }

  @override
  Future<void> deleteCard(String id) async {
    try {
      final doc = _cards.doc(id);
      final snapshot = await doc.get();
      if (snapshot.data()?['userId'] != _uid) {
        throw const CardServiceException('Không tìm thấy thiệp của bạn.');
      }
      await doc.delete();
    } on FirebaseException catch (error) {
      throw CardServiceException(_messageFor(error));
    }
  }

  String _messageFor(FirebaseException error) => switch (error.code) {
    'permission-denied' =>
      'Không có quyền truy cập. Hãy kiểm tra Firestore Security Rules.',
    'unavailable' ||
    'network-request-failed' => 'Không có kết nối mạng. Vui lòng thử lại.',
    _ => 'Không thể lưu thiệp. Vui lòng thử lại.',
  };

  Object? _jsonSafe(Object? value) {
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is Map) {
      return value.map(
        (key, item) => MapEntry(key.toString(), _jsonSafe(item)),
      );
    }
    if (value is List) return value.map(_jsonSafe).toList();
    return value;
  }
}
