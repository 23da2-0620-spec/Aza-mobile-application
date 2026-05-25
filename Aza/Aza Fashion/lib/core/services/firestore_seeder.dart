import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/app_assets.dart';
import 'package:flutter/material.dart';

class FirestoreSeeder {
  static Future<void> seedProducts({bool force = false}) async {
    final firestore = FirebaseFirestore.instance;
    final productsRef = firestore.collection('products');

    if (!force) {
      final snapshot = await productsRef.limit(1).get();
      if (snapshot.docs.isNotEmpty) {
        debugPrint("Products already exist, skipping seeding.");
        return;
      }
    } else {
      debugPrint("Force seeding: Clearing old products...");
      final allDocs = await productsRef.get();
      final deleteBatch = firestore.batch();
      for (var doc in allDocs.docs) {
        deleteBatch.delete(doc.reference);
      }
      await deleteBatch.commit();
    }

    debugPrint("Seeding fresh product data...");
    final List<Map<String, dynamic>> products = [];

    // All categories with 16 products each
    final categories = {
      'clothes': [
        AppAssets.clothesDownload1, AppAssets.clothesDownload2, AppAssets.clothesDownload3,
        AppAssets.clothesDownload4, AppAssets.clothesDownload5, AppAssets.clothesDownload6
      ],
      'tops': [
        AppAssets.topsDownload1, AppAssets.topsDownload2, AppAssets.topsDownload3,
        AppAssets.topsDownload4, AppAssets.topsDownload5, AppAssets.topsDownload6
      ],
      'shoes': [
        AppAssets.shoesDownload1, AppAssets.shoesDownload2, AppAssets.shoesDownload3,
        AppAssets.shoesDownload4, AppAssets.shoesDownload5, AppAssets.shoesDownload6
      ],
      'bangle': [
        AppAssets.bangleDownload1, AppAssets.bangleDownload2, AppAssets.bangleDownload3,
        AppAssets.bangleDownload4, AppAssets.bangleDownload5, AppAssets.bangleDownload6
      ],
      'bags': [
        AppAssets.bagsDownload1, AppAssets.bagsDownload2, AppAssets.bagsDownload3,
        AppAssets.bagsDownload4, AppAssets.bagsDownload5, AppAssets.bagsDownload6
      ],
      'shirt': [
        AppAssets.shirtDownload1, AppAssets.shirtDownload2, AppAssets.shirtDownload3,
        AppAssets.shirtDownload4, AppAssets.shirtDownload5, AppAssets.shirtDownload6
      ],
    };

    categories.forEach((category, assets) {
      for (int i = 0; i < 16; i++) {
        final asset = assets[i % assets.length];
        final name = '${category[0].toUpperCase()}${category.substring(1)} Item ${i + 1}';
        products.add({
          'image': asset,
          'name': name,
          'searchName': name.toLowerCase(),
          'price': 25.0 + (i * 3.5),
          'category': category,
          'description': 'This is a premium ${category} product, perfect for your fashion needs. Made with high-quality materials and modern design.',
        });
      }
    });

    // Write in batches of 50
    for (var i = 0; i < products.length; i += 50) {
      final batch = firestore.batch();
      final end = (i + 50 < products.length) ? i + 50 : products.length;
      for (var j = i; j < end; j++) {
        final docRef = productsRef.doc();
        batch.set(docRef, products[j]);
      }
      await batch.commit();
      debugPrint("Batch ${i ~/ 50 + 1} committed.");
    }
    
    debugPrint("Seeding completed: ${products.length} products added.");
  }
}
