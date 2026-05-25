import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cart_service.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Place Order
  Future<String?> placeOrder({
    required List<CartItem> items,
    required double total,
    required String address,
    required String paymentMethod,
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return 'User not logged in';

      final orderData = {
        'userId': uid,
        'items': items.map((item) => item.toMap()).toList(),
        'total': total,
        'address': address,
        'paymentMethod': paymentMethod,
        'status': 'Processing',
        'orderDate': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('orders').add(orderData);
      
      return null; // Success
    } catch (e) {
      return e.toString();
    }
  }

  // Get Order History
  Stream<QuerySnapshot> getOrderHistory() {
    final uid = _auth.currentUser?.uid;
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .snapshots();
  }
}
