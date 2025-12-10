import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/shared_widgets.dart';


class HomePortalScreen extends StatelessWidget {
  const HomePortalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/home'),
      appBar: AppBar(
        title: const Text('LPU Queue Portal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.lpuRed,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Hero Section
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10)]),
                child: Center(child: Text('L', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: AppTheme.lpuRed))),
              ),
              const SizedBox(height: 24),
              const Text('Decentralized Queue & Payment', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textMain), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              const Text('Secure, immutable, and efficient transaction processing powered by Polygon Smart Contracts.', style: TextStyle(color: AppTheme.textMuted, fontSize: 14), textAlign: TextAlign.center),
              const SizedBox(height: 40),

              // Cards Grid
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: [
                  PortalCard(
                    title: 'Student View',
                    description: 'Pay Tuition & Get Ticket',
                    icon: Icons.person_outline,
                    iconColor: AppTheme.lpuRed,
                    bgColor: const Color(0xFFFFf5f5),
                    onTap: () => Navigator.pushNamed(context, '/student'),
                  ),
                  PortalCard(
                    title: 'Cashier View',
                    description: 'Manage & Verify',
                    icon: Icons.apps,
                    iconColor: const Color(0xFFd69e2e),
                    bgColor: const Color(0xFFfffaf0),
                    onTap: () => Navigator.pushNamed(context, '/cashier'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Superadmin Card (Wide)
              SizedBox(
                width: 460, // Mimic original wide card width
                child: PortalCard(
                  title: 'Superadmin Portal',
                  description: 'System Monitoring & Audits',
                  icon: Icons.security,
                  iconColor: AppTheme.info,
                  bgColor: const Color(0xFFebf8ff),
                  isWide: true,
                  onTap: () => Navigator.pushNamed(context, '/admin'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}