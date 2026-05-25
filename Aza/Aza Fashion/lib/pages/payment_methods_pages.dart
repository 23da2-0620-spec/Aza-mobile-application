import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/services/cart_service.dart';
import '../core/services/order_service.dart';
import '../core/services/user_service.dart';
import 'order_page.dart';

class CardPaymentPage extends StatelessWidget {
  const CardPaymentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Card Payment', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF5D103D),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Card Number',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Expiry (MM/YY)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'CVV',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    obscureText: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: 'Card Holder Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _handlePayment(context, 'Credit/Debit Card'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5D103D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('PAY NOW'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePayment(BuildContext context, String method) async {
    final cartService = CartService();
    // We need to fetch the items from the stream. This is a bit tricky in a Stateless widget button.
    // For simplicity, I'll update CartService to keep a local list too, or fetch it once.
    
    // Let's assume we can get the latest list from the stream.
    // Actually, I'll just fetch the cart once from Firestore.
    final items = await cartService.cartStream.first;
    final total = items.fold(0.0, (sum, item) => sum + (item.price * item.quantity)) + 10.0; // + delivery
    final address = UserService().address;

    final error = await OrderService().placeOrder(
      items: items,
      total: total,
      address: address,
      paymentMethod: method,
    );

    if (error == null) {
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Order Successful'),
            content: const Text('Your order has been placed and saved to Firestore!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => const OrderPage()));
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $error')));
      }
    }
  }
}

class UpiPaymentPage extends StatelessWidget {
  const UpiPaymentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('UPI / Wallet', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF5D103D),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'UPI ID (e.g., user@bank)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            Text('Or select a wallet', style: GoogleFonts.poppins(fontSize: 16)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildWalletIcon('Paytm'),
                _buildWalletIcon('Google Pay'),
                _buildWalletIcon('PhonePe'),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _handlePayment(context, 'UPI / Wallet'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5D103D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('PAY NOW'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePayment(BuildContext context, String method) async {
    final cartService = CartService();
    final items = await cartService.cartStream.first;
    final total = items.fold(0.0, (sum, item) => sum + (item.price * item.quantity)) + 10.0;
    final address = UserService().address;

    final error = await OrderService().placeOrder(
      items: items,
      total: total,
      address: address,
      paymentMethod: method,
    );

    if (error == null) {
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Order Successful'),
            content: const Text('Your order has been placed and saved to Firestore!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => const OrderPage()));
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  Widget _buildWalletIcon(String name) {
    return Column(
      children: [
        const CircleAvatar(radius: 25, backgroundColor: Colors.grey),
        const SizedBox(height: 4),
        Text(name, style: GoogleFonts.poppins(fontSize: 12)),
      ],
    );
  }
}

class NetBankingPage extends StatelessWidget {
  const NetBankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Net Banking', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF5D103D),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Select your Bank', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _buildBankItem(context, 'HDFC Bank'),
          _buildBankItem(context, 'ICICI Bank'),
          _buildBankItem(context, 'State Bank of India'),
          _buildBankItem(context, 'Axis Bank'),
          _buildBankItem(context, 'Kotak Mahindra Bank'),
        ],
      ),
    );
  }

  Widget _buildBankItem(BuildContext context, String bankName) {
    return Card(
      child: ListTile(
        title: Text(bankName, style: GoogleFonts.poppins()),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _handlePayment(context, 'Net Banking ($bankName)'),
      ),
    );
  }

  Future<void> _handlePayment(BuildContext context, String method) async {
    final cartService = CartService();
    final items = await cartService.cartStream.first;
    final total = items.fold(0.0, (sum, item) => sum + (item.price * item.quantity)) + 10.0;
    final address = UserService().address;

    final error = await OrderService().placeOrder(
      items: items,
      total: total,
      address: address,
      paymentMethod: method,
    );

    if (error == null) {
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Order Successful'),
            content: const Text('Your order has been placed!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => const OrderPage()));
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }
}

class CodPage extends StatelessWidget {
  const CodPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cash on Delivery', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF5D103D),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Confirm Delivery Address',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(UserService().address.isEmpty ? 'No address provided' : UserService().address),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _handlePayment(context, 'Cash on Delivery'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5D103D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('CONFIRM ORDER'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePayment(BuildContext context, String method) async {
    final cartService = CartService();
    final items = await cartService.cartStream.first;
    final total = items.fold(0.0, (sum, item) => sum + (item.price * item.quantity)) + 10.0;
    final address = UserService().address;

    final error = await OrderService().placeOrder(
      items: items,
      total: total,
      address: address,
      paymentMethod: method,
    );

    if (error == null) {
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Order Confirmed'),
            content: const Text('Your order has been placed successfully!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => const OrderPage()));
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }
}
