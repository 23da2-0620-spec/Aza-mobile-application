import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'payment_methods_pages.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String? selectedMethod;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Payment', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF5D103D),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Payment Method',
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildPaymentOption(Icons.credit_card, 'Credit/Debit Card', 'card'),
            _buildPaymentOption(Icons.account_balance_wallet, 'UPI / Wallet', 'upi'),
            _buildPaymentOption(Icons.account_balance, 'Net Banking', 'net'),
            _buildPaymentOption(Icons.money, 'Cash on Delivery', 'cod'),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (selectedMethod == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select a payment method first!')),
                    );
                  } else {
                    _navigateToSelectedPage();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5D103D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('CONFIRM PAYMENT'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToSelectedPage() {
    Widget targetPage;
    switch (selectedMethod) {
      case 'card':
        targetPage = const CardPaymentPage();
        break;
      case 'upi':
        targetPage = const UpiPaymentPage();
        break;
      case 'net':
        targetPage = const NetBankingPage();
        break;
      case 'cod':
        targetPage = const CodPage();
        break;
      default:
        return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (context) => targetPage));
  }

  Widget _buildPaymentOption(IconData icon, String title, String value) {
    bool isSelected = selectedMethod == value;
    return Card(
      elevation: isSelected ? 4 : 1,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected ? const BorderSide(color: Color(0xFF5D103D), width: 2) : BorderSide.none,
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF5D103D)),
        title: Text(title, style: GoogleFonts.poppins()),
        trailing: Icon(
          isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: isSelected ? const Color(0xFF5D103D) : Colors.grey,
        ),
        onTap: () {
          setState(() {
            selectedMethod = value;
          });
        },
      ),
    );
  }
}
