import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../pages/home_page.dart';
import '../../pages/category_page.dart';
import '../../pages/wishlist_page.dart';
import '../../pages/profile_page.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  const CustomBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildBottomNavItem(context, Icons.home, 'Home', isActive: currentIndex == 0, onTap: () {
            if (currentIndex != 0) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HomePage()),
                (route) => false,
              );
            }
          }),
          _buildBottomNavItem(context, Icons.category, 'Categories', isActive: currentIndex == 1, onTap: () {
            if (currentIndex != 1) {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const CategoryPage()));
            }
          }),
          _buildBottomNavItem(context, Icons.favorite, 'Wishlist', isActive: currentIndex == 2, onTap: () {
            if (currentIndex != 2) {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const WishlistPage()));
            }
          }),
          _buildBottomNavItem(context, Icons.person, 'Profile', isActive: currentIndex == 3, onTap: () {
            if (currentIndex != 3) {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage()));
            }
          }),
        ],
      ),
    );
  }

  Widget _buildBottomNavItem(BuildContext context, IconData icon, String label, {bool isActive = false, int count = 0, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Icon(icon, size: 35, color: isActive ? const Color(0xFF5D103D) : Colors.black),
              if (count > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Color(0xFF5D103D),
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '$count',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          Text(
            label,
            style: GoogleFonts.crimsonText(
              fontSize: 14,
              color: isActive ? const Color(0xFF5D103D) : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
