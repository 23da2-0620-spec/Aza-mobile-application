import 'package:cloud_firestore/cloud_firestore.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all products
  Stream<QuerySnapshot> getAllProducts() {
    return _firestore.collection('products').snapshots();
  }

  // Get products by category
  Stream<QuerySnapshot> getProductsByCategory(String category) {
    return _firestore
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots();
  }

  // Search products
  Stream<QuerySnapshot> searchProducts(String query) {
    return _firestore
        .collection('products')
        .where('searchName', isGreaterThanOrEqualTo: query)
        .where('searchName', isLessThanOrEqualTo: query + '\uf8ff')
        .snapshots();
  }
}
