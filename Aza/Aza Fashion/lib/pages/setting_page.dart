import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/services/theme_service.dart';
import '../core/services/auth_service.dart';
import 'first_page.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeService();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListenableBuilder(
            listenable: themeService,
            builder: (context, _) {
              return ListTile(
                leading: Icon(
                  themeService.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                  color: const Color(0xFF5D103D),
                ),
                title: Text(
                  'Dark Mode',
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
                trailing: Switch(
                  value: themeService.isDarkMode,
                  onChanged: (value) {
                    themeService.toggleTheme();
                  },
                  activeColor: const Color(0xFF5D103D),
                ),
              );
            },
          ),
          const Divider(),
          _buildSettingItem(Icons.person_outline, 'Account Settings'),
          _buildSettingItem(Icons.notifications_none, 'Notifications'),
          _buildSettingItem(Icons.lock_outline, 'Privacy & Security'),
          _buildSettingItem(Icons.help_outline, 'Help Center'),
          _buildSettingItem(Icons.info_outline, 'About AZA Fashion'),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton(
              onPressed: () async {
                await AuthService().signOut();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const FirstPage()),
                    (route) => false,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                'Logout',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF5D103D)),
      title: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 16),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {},
    );
  }
}
