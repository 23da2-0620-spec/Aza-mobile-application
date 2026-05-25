import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WishlistService extends ChangeNotifier {
  static final WishlistService _instance = WishlistService._internal();
  factory WishlistService() => _instance;
  WishlistService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference get _wishlistCollection {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('User not logged in');
    return _firestore.collection('users').doc(uid).collection('wishlist');
  }

  // Stream of wishlist items
  Stream<List<Map<String, dynamic>>> get wishlistStream {
    try {
      return _wishlistCollection.snapshots().map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return data;
        }).toList();
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<void> toggleWishlist(Map<String, dynamic> product) async {
    try {
      final snapshot = await _wishlistCollection
          .where('name', isEqualTo: product['name'])
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        await snapshot.docs.first.reference.delete();
      } else {
        await _wishlistCollection.add({
          'name': product['name'],
          'image': product['image'],
          'price': product['price'],
          'addedAt': FieldValue.serverTimestamp(),
        });
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error toggling wishlist: $e');
    }
  }

  // Check if product is in wishlist
  Future<bool> isFavorite(String productName) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    
    final snapshot = await _wishlistCollection
        .where('name', isEqualTo: productName)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }
}
