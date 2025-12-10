import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import '../services/auth_service.dart'; // Import Auth Service

// --- SIDEBAR / DRAWER (Used on all dashboard views) ---
class AppDrawer extends StatelessWidget {
  final String currentRoute;
  const AppDrawer({super.key, required this.currentRoute});

  void _handleLogout(BuildContext context) {
    // 1. Clear session
    AuthService().logout();

    // 2. Navigate to Login and remove all previous routes (prevent back button)
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (Route<dynamic> route) => false);
  }

  @override
  Widget build(BuildContext context) {
    // Get the current user role
    final role = AuthService().currentUser['role'] ?? 'guest';
    final bool isAdmin = role == 'admin';
    final bool isStaff = role == 'cashier' || isAdmin;
    final bool isStudent = role == 'student';

    return Drawer(
      width: 260,
      backgroundColor: AppTheme.lpuRed,
      child: Column(
        children: [
          // Header
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
                  child: Row(
                    children: [
                      const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.school, color: AppTheme.lpuRed)),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("LPU Queue", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          Text(role.toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      )
                    ],
                  ),
                ),

                // Show Home only if not a strict role-based redirect
                if (!isStudent && !isStaff && !isAdmin)
                  _NavItem(icon: Icons.home_outlined, title: "Home", route: '/home', currentRoute: currentRoute),

                // Student View (Visible to everyone for payment/queue check)
                _NavItem(icon: Icons.person_outline, title: "Student View", route: '/student', currentRoute: currentRoute),

                // Cashier View (Visible only to Staff and Admin)
                if (isStaff)
                  _NavItem(icon: Icons.apps_outlined, title: "Cashier View", route: '/cashier', currentRoute: currentRoute),

                // Superadmin (Visible only to Admin)
                if (isAdmin)
                  _NavItem(icon: Icons.security, title: "Superadmin", route: '/admin', currentRoute: currentRoute),
              ],
            ),
          ),

          // Footer with Logout
          const Divider(color: Colors.white24),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 20),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.white, size: 20),
              title: const Text("Logout", style: TextStyle(color: Colors.white, fontSize: 14)),
              onTap: () => _handleLogout(context),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              horizontalTitleGap: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String route;
  final String currentRoute;

  const _NavItem({required this.icon, required this.title, required this.route, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    bool isActive = route == currentRoute;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListTile(
        leading: Icon(icon, color: Colors.white, size: 20),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
        onTap: () {
          Navigator.pop(context); // Close the drawer
          if (!isActive) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
        tileColor: isActive ? Colors.white.withOpacity(0.2) : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        horizontalTitleGap: 0,
      ),
    );
  }
}