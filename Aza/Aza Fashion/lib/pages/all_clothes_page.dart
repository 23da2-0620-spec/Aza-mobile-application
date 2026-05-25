import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AllClothesPage extends StatelessWidget {
  const AllClothesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('All Clothes', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF5D103D),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Text('All Clothes Collection coming soon!', style: GoogleFonts.poppins()),
      ),
    );
  }
}
