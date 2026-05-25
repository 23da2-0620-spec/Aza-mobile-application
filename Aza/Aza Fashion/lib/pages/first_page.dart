import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'signin_page.dart';
import 'home_page.dart';
import '../core/constants/app_assets.dart';
import '../core/services/auth_service.dart';
import '../core/services/firestore_seeder.dart';

class FirstPage extends StatefulWidget {
  const FirstPage({super.key});

  @override
  State<FirstPage> createState() => _FirstPageState();
}

class _FirstPageState extends State<FirstPage> {
  bool _isSeeding = false;

  Future<void> _handleSkip() async {
    setState(() => _isSeeding = true);
    
    try {
      final auth = AuthService();
      final error = await auth.signInAnonymously();
      
      if (error == null) {
        // This is the CRITICAL STEP: We wait for the collection to start
        await FirestoreSeeder.seedProducts(force: true);
        
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
            (route) => false,
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Auth Error: $error')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Seeding Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSeeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5D5DA),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60),
            Text(
              'AZA',
              style: GoogleFonts.playfairDisplay(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF5D103D),
                letterSpacing: 2,
              ),
            ),
            Text(
              'Fashion Store',
              style: GoogleFonts.lobster(
                fontSize: 32,
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
            const Spacer(),
            Image.asset(
              AppAssets.firstPageDownload1,
              height: 400,
              fit: BoxFit.contain,
            ),
            const Spacer(),
            Text(
              'Style that defines you',
              style: GoogleFonts.crimsonText(
                fontSize: 24,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildDot(isActive: true),
                _buildDot(isActive: false),
                _buildDot(isActive: false),
              ],
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSeeding ? null : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SigninPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5D103D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Get Started',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _isSeeding 
              ? const CircularProgressIndicator(color: Color(0xFF5D103D))
              : TextButton(
                  onPressed: _handleSkip,
                  child: Text(
                    'Skip & Sync Store',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),
                ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDot({required bool isActive}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? Colors.black : Colors.black26,
      ),
    );
  }
}
