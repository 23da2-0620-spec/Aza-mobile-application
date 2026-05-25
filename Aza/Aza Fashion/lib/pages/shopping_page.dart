import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ShoppingPage extends StatelessWidget {
  const ShoppingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Shopping', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF5D103D),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Text('Start your shopping journey!', style: GoogleFonts.poppins()),
      ),
    );
  }
}
