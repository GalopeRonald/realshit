import 'package:flutter/foundation.dart'; // Needed for kIsWeb
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'constants/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/portal/home_portal_screen.dart';
import 'screens/portal/student_view_screen.dart';
import 'screens/portal/cashier_view_screen.dart';
import 'screens/portal/admin_view_screen.dart';
import 'screens/auth/login_screen.dart';

// --- THIS IS THE ENTRY POINT ---
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (kIsWeb) {
      // For Web, we must manually provide the keys.
      // INJECTED KEYS: The Firebase configuration provided by the user.
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyChmjWZhfDanrSMc3zO8L-Xy7_rZDqkrsc", // Injected
          appId: "1:44237232264:web:22a043c7b3b76e969e273d", // Injected
          messagingSenderId: "44237232264", // Injected
          projectId: "lpu-queue", // Injected
          authDomain: "lpu-queue.firebaseapp.com", // Injected
          storageBucket: "lpu-queue.firebasestorage.app", // Injected
        ),
      );
    } else {
      // For Mobile (Android/iOS), config is read from google-services.json / GoogleService-Info.plist
      await Firebase.initializeApp();
    }
  } catch (e) {
    print("Firebase Initialization Error: $e");
  }

  runApp(const LpuQueueApp());
}

class LpuQueueApp extends StatelessWidget {
  const LpuQueueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LPU Queue',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const SplashScreen(),
      routes: {
        // CLEANED ROUTE MAP: Ensured all commas are present and correct
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomePortalScreen(),
        '/student': (context) => StudentViewScreen(),
        '/cashier': (context) => const CashierViewScreen(),
        '/admin': (context) => const AdminViewScreen(),
      },
    );
  }
}