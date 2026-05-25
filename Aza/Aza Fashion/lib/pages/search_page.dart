import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/services/product_service.dart';
import '../core/services/cart_service.dart';
import 'cart_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF5D103D),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search products...',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value.toLowerCase();
            });
          },
        ),
        actions: [
          if (_searchQuery.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.white),
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = "";
                });
              },
            ),
        ],
      ),
      body: _searchQuery.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Search for your favorite items',
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[500]),
                  ),
                ],
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: ProductService().searchProducts(_searchQuery),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                final products = snapshot.data?.docs ?? [];
                
                if (products.isEmpty) {
                  return Center(
                    child: Text(
                      'No products found matching "$_searchQuery"',
                      style: GoogleFonts.poppins(fontSize: 16),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final data = products[index].data() as Map<String, dynamic>;
                    return _buildProductCard(context, data);
                  },
                );
              },
            ),
    );
  }

  Widget _buildProductCard(BuildContext context, Map<String, dynamic> data) {
    final assetPath = data['image'] ?? '';
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100]!.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                CartService().addToCart(CartItem(
                  assetPath: assetPath,
                  title: data['name'] ?? '',
                  price: (data['price'] ?? 0.0).toDouble(),
                ));
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CartPage()));
              },
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: assetPath.startsWith('assets')
                    ? Image.asset(assetPath, width: double.infinity, fit: BoxFit.cover)
                    : Image.network(assetPath, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['name'] ?? '',
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  data['price'] is num 
                      ? '\$${(data['price'] as num).toStringAsFixed(2)}'
                      : (data['price']?.toString() ?? '\$0.00'),
                  style: GoogleFonts.crimsonText(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF5D103D)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
