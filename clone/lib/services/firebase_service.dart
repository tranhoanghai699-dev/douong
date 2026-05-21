import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseService {
  // Avoid creating global instances that may trigger Firebase JS interop errors on web

  Future<String> uploadUserImage(File file, String userId) async {
    try {
      final storage = FirebaseStorage.instance;
      final path =
          'users/$userId/images/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = storage.ref().child(path);
      await ref.putFile(file);
      final url = await ref.getDownloadURL();
      return url;
    } catch (e) {
      // Convert any FirebaseException or JS interop error to a plain Dart Exception
      throw Exception('Firebase upload error: ${e.toString()}');
    }
  }

  Future<DocumentReference> saveImageMetadata(
    String userId,
    String imageUrl, {
    String? description,
  }) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final col = firestore
          .collection('users')
          .doc(userId)
          .collection('images');
      return await col.add({
        'url': imageUrl,
        'description': description ?? '',
        'uploadedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Firebase save metadata error: ${e.toString()}');
    }
  }

  Stream<QuerySnapshot> userImagesStream(String userId) {
    try {
      final firestore = FirebaseFirestore.instance;
      return firestore
          .collection('users')
          .doc(userId)
          .collection('images')
          .orderBy('uploadedAt', descending: true)
          .snapshots();
    } catch (e) {
      // If Firestore is not available (e.g., web not configured), return empty stream
      // and log the original error.
      // Using Stream.empty prevents throwing FirebaseException to JS interop.
      // ignore: avoid_print
      debugPrint('userImagesStream fallback due to error: $e');
      return const Stream.empty();
    }
  }
}
