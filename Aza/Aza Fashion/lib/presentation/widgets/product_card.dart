import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/services/wishlist_service.dart';
import '../../core/services/cart_service.dart';
import '../../pages/product_details_page.dart';
import '../../pages/cart_page.dart';

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const ProductCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final assetPath = data['image'] ?? '';
    final name = data['name'] ?? 'Product';
    final price = data['price'] ?? 0.0;
    final wishlistService = WishlistService();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            spreadRadius: 1,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductDetailsPage(
                          image: assetPath,
                          name: name,
                          price: price is num ? price.toDouble() : 0.0,
                        ),
                      ),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: assetPath.startsWith('assets')
                        ? Image.asset(assetPath, width: double.infinity, fit: BoxFit.cover)
                        : Image.network(assetPath, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image)),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: ListenableBuilder(
                    listenable: wishlistService,
                    builder: (context, _) {
                      return FutureBuilder<bool>(
                        future: wishlistService.isFavorite(name),
                        builder: (context, snapshot) {
                          final isFav = snapshot.data ?? false;
                          return GestureDetector(
                            onTap: () async {
                              await wishlistService.toggleWishlist(data);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: Colors.red,
                                size: 20,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${price is num ? price.toStringAsFixed(2) : '0.00'}',
                      style: GoogleFonts.crimsonText(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF5D103D),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_shopping_cart, size: 20, color: Color(0xFF5D103D)),
                      onPressed: () {
                        CartService().addToCart(CartItem(
                          assetPath: assetPath,
                          title: name,
                          price: price is num ? price.toDouble() : 0.0,
                        ));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to Cart!')));
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
