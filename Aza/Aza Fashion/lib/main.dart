import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'pages/first_page.dart';
import 'pages/home_page.dart';
import 'core/services/theme_service.dart';
import 'core/services/firestore_seeder.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint("Firebase initialized successfully");
    
    // Force seed products to ensure correct paths
    FirestoreSeeder.seedProducts(force: true).catchError((e) {
      debugPrint("Seeding error: $e");
    });
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeService();
    
    // Global Error Handling
    ErrorWidget.builder = (FlutterErrorDetails details) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Text(
                'A technical error occurred:\n\n${details.exception}',
                style: const TextStyle(color: Colors.red, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    };

    return ListenableBuilder(
      listenable: themeService,
      builder: (context, _) {
        return MaterialApp(
          title: 'Aza Fashion',
          debugShowCheckedModeBanner: false,
          theme: themeService.currentTheme,
          home: FirebaseAuth.instance.currentUser != null ? const HomePage() : const FirstPage(),
        );
      }
    );
  }
}
