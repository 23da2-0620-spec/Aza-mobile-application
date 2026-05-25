import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_assets.dart';
import '../core/services/auth_service.dart';
import 'cart_page.dart';
import 'payment_page.dart';
import 'first_page.dart';
import 'setting_page.dart';
import 'wishlist_page.dart';
import 'order_page.dart';
import 'edit_profile_page.dart';
import '../presentation/widgets/custom_bottom_nav.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: AuthService().getUserData(),
          builder: (context, snapshot) {
            String name = 'Guest User';
            String email = 'Not Signed In';
            
            if (snapshot.hasData && snapshot.data!.exists) {
              final data = snapshot.data!.data() as Map<String, dynamic>;
              name = data['name'] ?? name;
              email = data['email'] ?? email;
            }

            return Column(
              children: [
                // Top Profile Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 20, bottom: 30),
                  decoration: const BoxDecoration(
                    color: Color(0xFF5D103D),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 70,
                            backgroundImage: AssetImage(AppAssets.profileDownload1),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person_pin_outlined, color: Colors.black, size: 30),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        name,
                        style: GoogleFonts.crimsonText(
                          fontSize: 32,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        email,
                        style: GoogleFonts.crimsonText(
                          fontSize: 24,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Options List
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _buildOptionItem(context, Icons.person_outline, 'Edit Profile', onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditProfilePage(
                              currentName: name,
                              currentEmail: email,
                            ),
                          ),
                        );
                      }),
                      _buildOptionItem(context, Icons.phone_android, 'My Orders', onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const OrderPage()));
                      }),
                      _buildOptionItem(context, Icons.location_on_outlined, 'Addresses'),
                      _buildOptionItem(context, Icons.payment_outlined, 'Payment', onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentPage()));
                      }),
                      _buildOptionItem(context, Icons.favorite_border, 'Wishlist', onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const WishlistPage()));
                      }),
                      _buildOptionItem(context, Icons.settings_outlined, 'Settings', onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingPage()));
                      }),
                      
                      const SizedBox(height: 20),
                      
                      // Logout
                      _buildOptionItem(
                        context, 
                        Icons.logout, 
                        'Logout', 
                        isDestructive: true,
                        onTap: () async {
                          await AuthService().signOut();
                          if (context.mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const FirstPage()),
                              (route) => false,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 4),
    );
  }

  Widget _buildOptionItem(BuildContext context, IconData icon, String title, {VoidCallback? onTap, bool isDestructive = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).dividerColor),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 30, color: isDestructive ? Colors.red : null),
            const SizedBox(width: 40),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.crimsonText(
                  fontSize: 28,
                  color: isDestructive ? Colors.red : null,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 24, color: isDestructive ? Colors.red : null),
          ],
        ),
      ),
    );
  }
}
