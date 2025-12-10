import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/custom_input.dart';
import 'register_screen.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;

  void _handleLogin() async {
    setState(() => _isLoading = true);

    final id = _idController.text.trim();
    final password = _passController.text.trim();

    final success = await AuthService().login(id, password);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      final role = AuthService().currentUser['role'];

      // --- ENFORCE ROLE-SPECIFIC NAVIGATION ---
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin');
      } else if (role == 'cashier') {
        Navigator.pushReplacementNamed(context, '/cashier');
      } else if (role == 'student') {
        // Students are sent directly to the Student View
        Navigator.pushReplacementNamed(context, '/student');
      } else {
        // Fallback for undefined roles, sending them to the general home/select screen
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login Failed. Check credentials.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const RedBackgroundShape(),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                surfaceTintColor: Colors.white,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Welcome\nLPU!', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.lpuRed, fontSize: 32, fontWeight: FontWeight.w800, height: 1.2)),
                      const SizedBox(height: 30),
                      CustomInput(controller: _idController, hint: 'Student Number / Staff ID', icon: Icons.badge_outlined, keyboardType: TextInputType.text),
                      const SizedBox(height: 15),
                      CustomInput(controller: _passController, hint: 'Password', icon: Icons.lock_outline, isPassword: true),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.lpuRed, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 5),
                          child: Text(_isLoading ? 'Authenticating...' : 'Login', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (c) => const RegisterScreen()));
                        },
                        child: const Text('Create a Student Account', style: TextStyle(color: Colors.grey, fontSize: 12, decoration: TextDecoration.underline)),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}