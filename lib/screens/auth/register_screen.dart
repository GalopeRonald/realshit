import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/custom_input.dart';

// --- REGISTER SCREEN (Async Update) ---
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;

  void _handleRegister() async {
    if (!mounted) return;

    if (_idController.text.isNotEmpty && _nameController.text.isNotEmpty) {
      setState(() => _isLoading = true);

      // Perform Async Registration (Saves to Firestore)
      await AuthService().register(
          _idController.text.trim(),
          _nameController.text.trim(),
          _emailController.text.trim(),
          _passController.text.trim()
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account Successfully Created! Please Login.')));
      Navigator.pop(context); // Go back to login screen
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in all fields.')));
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
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Create\nAccount', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.lpuRed, fontSize: 32, fontWeight: FontWeight.w800, height: 1.2)),
                      const SizedBox(height: 30),
                      CustomInput(controller: _idController, hint: 'Student Number', keyboardType: TextInputType.number),
                      const SizedBox(height: 15),
                      CustomInput(controller: _nameController, hint: 'Full Name'),
                      const SizedBox(height: 15),
                      CustomInput(controller: _emailController, hint: 'LPU Email Address', keyboardType: TextInputType.emailAddress),
                      const SizedBox(height: 15),
                      CustomInput(controller: _passController, hint: 'Password', isPassword: true),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.lpuRed, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 5),
                          child: Text(_isLoading ? 'Saving...' : 'Create Account', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Already have an account? Login here', style: TextStyle(color: Colors.grey, fontSize: 12, decoration: TextDecoration.underline))),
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