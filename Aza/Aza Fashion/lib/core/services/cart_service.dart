import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartItem {
  final String id; // Firestore document ID
  final String assetPath;
  final String title;
  final double price;
  int quantity;

  CartItem({
    this.id = '',
    required this.assetPath,
    required this.title,
    required this.price,
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'assetPath': assetPath,
      'title': title,
      'price': price,
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(String id, Map<String, dynamic> map) {
    return CartItem(
      id: id,
      assetPath: map['assetPath'] ?? '',
      title: map['title'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      quantity: map['quantity'] ?? 1,
    );
  }
}

class CartService extends ChangeNotifier {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference get _cartCollection {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('User not logged in');
    return _firestore.collection('users').doc(uid).collection('cart');
  }

  // Stream of cart items
  Stream<List<CartItem>> get cartStream {
    try {
      return _cartCollection.snapshots().map((snapshot) {
        return snapshot.docs.map((doc) {
          return CartItem.fromMap(doc.id, doc.data() as Map<String, dynamic>);
        }).toList();
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<void> addToCart(CartItem item) async {
    try {
      // Check if item with same assetPath already exists
      final snapshot = await _cartCollection
          .where('assetPath', isEqualTo: item.assetPath)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        final currentQty = doc['quantity'] ?? 1;
        await doc.reference.update({'quantity': currentQty + 1});
      } else {
        await _cartCollection.add(item.toMap());
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding to cart: $e');
    }
  }

  Future<void> removeFromCart(String itemId) async {
    try {
      await _cartCollection.doc(itemId).delete();
      notifyListeners();
    } catch (e) {
      debugPrint('Error removing from cart: $e');
    }
  }

  Future<void> incrementQuantity(String itemId, int currentQty) async {
    try {
      await _cartCollection.doc(itemId).update({'quantity': currentQty + 1});
      notifyListeners();
    } catch (e) {
      debugPrint('Error incrementing quantity: $e');
    }
  }

  Future<void> decrementQuantity(String itemId, int currentQty) async {
    try {
      if (currentQty > 1) {
        await _cartCollection.doc(itemId).update({'quantity': currentQty - 1});
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error decrementing quantity: $e');
    }
  }

  Future<void> clearCart() async {
    try {
      final snapshot = await _cartCollection.get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing cart: $e');
    }
  }
}
