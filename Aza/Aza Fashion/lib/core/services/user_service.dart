import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService extends ChangeNotifier {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _name = 'Guest';
  String _email = 'guest@example.com';
  String _address = '';

  String get name => _name;
  String get email => _email;
  String get address => _address;

  // Update Firestore and Local data
  Future<void> updateUserData({
    required String name,
    required String email,
    required String address,
  }) async {
    _name = name;
    _email = email;
    _address = address;
    
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      await _firestore.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'address': address,
      }, SetOptions(merge: true));
    }
    
    notifyListeners();
  }

  // Fetch from Firestore
  Future<void> fetchUserData() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        _name = data['name'] ?? 'Guest';
        _email = data['email'] ?? 'guest@example.com';
        _address = data['address'] ?? '';
        notifyListeners();
      }
    }
  }
}
