import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/services/cart_service.dart';
import 'checkout_info_page.dart';
import '../presentation/widgets/custom_bottom_nav.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cartService = CartService();

    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<CartItem>>(
          stream: cartService.cartStream,
          builder: (context, snapshot) {
            final items = snapshot.data ?? [];
            final subtotal = items.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
            final totalItems = items.fold(0, (sum, item) => sum + item.quantity);

            return Column(
              children: [
                // Top Bar
                Container(
                  color: const Color(0xFF5D103D),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text(
                        'My Cart',
                        style: GoogleFonts.crimsonText(
                          fontSize: 32,
                          color: Colors.white,
                        ),
                      ),
                      const Icon(Icons.search, color: Colors.white, size: 30),
                    ],
                  ),
                ),

                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
                              const SizedBox(height: 16),
                              Text(
                                'Your cart is empty',
                                style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            return _buildCartItem(context, items[index]);
                          },
                        ),
                ),

                // Summary Section
                if (items.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        _buildSummaryRow(
                          'Sub Total($totalItems item)',
                          '\$${subtotal.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 12),
                        _buildSummaryRow('Delivery Fee', '\$10.00'),
                        const SizedBox(height: 12),
                        _buildSummaryRow('Discount', '0%'),
                        const SizedBox(height: 24),

                        // Checkout Button
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const CheckoutInfoPage()),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Proceed to Checkout',
                                  style: GoogleFonts.crimsonText(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const Icon(Icons.arrow_circle_right_outlined, size: 35),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 2),
    );
  }

  Widget _buildCartItem(BuildContext context, CartItem item) {
    final cartService = CartService();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[400]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
            child: item.assetPath.startsWith('assets')
                ? Image.asset(
                    item.assetPath,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const SizedBox(width: 100, height: 100, child: Icon(Icons.broken_image)),
                  )
                : Image.network(
                    item.assetPath,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const SizedBox(width: 100, height: 100, child: Icon(Icons.broken_image)),
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: GoogleFonts.crimsonText(fontSize: 22, color: Colors.black),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                        cartService.removeFromCart(item.id);
                      },
                    ),
                  ],
                ),
                Text(
                  '\$${item.price.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(border: Border.all(color: Colors.black)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => cartService.decrementQuantity(item.id, item.quantity),
                        child: const Icon(Icons.remove, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Text('${item.quantity}', style: GoogleFonts.poppins(fontSize: 18)),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => cartService.incrementQuantity(item.id, item.quantity),
                        child: const Icon(Icons.add, size: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.crimsonText(fontSize: 22, fontWeight: FontWeight.w400)),
        Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
