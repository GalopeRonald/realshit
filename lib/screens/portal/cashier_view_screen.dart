import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/shared_widgets.dart';

class CashierViewScreen extends StatefulWidget {
  const CashierViewScreen({super.key});
  @override
  State<CashierViewScreen> createState() => _CashierViewScreenState();
}

class _CashierViewScreenState extends State<CashierViewScreen> {
  void _callNext(int currentServing) {
    int next = currentServing + 1;
    FirestoreService().callNext(next);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Calling A-$next...")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/cashier'),
      appBar: AppBar(
          title: const Text('Cashier View', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: AppTheme.lpuRed,
          iconTheme: const IconThemeData(color: Colors.white)
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            bool isMobile = constraints.maxWidth < 800;

            // 1. DASHBOARD STATS WIDGET
            Widget dashboardStats = StreamBuilder<List<Map<String, dynamic>>>(
              stream: FirestoreService().getLedgerStream(),
              builder: (context, snapshot) {
                final data = snapshot.data ?? [];

                int waitingCount = data.where((item) => item['status'] == 'WAITING').length;
                int servedCount = data.where((item) => item['status'] == 'SERVED').length;
                String lastTicket = data.isNotEmpty ? data.first['ticket'] : '---';

                return Row(
                  children: [
                    Expanded(child: _DashboardCard(label: "Pending", value: waitingCount.toString(), icon: Icons.hourglass_empty, color: Colors.orange)),
                    const SizedBox(width: 12),
                    Expanded(child: _DashboardCard(label: "Served Today", value: servedCount.toString(), icon: Icons.check_circle_outline, color: Colors.green)),
                    const SizedBox(width: 12),
                    Expanded(child: _DashboardCard(label: "Last Issued", value: lastTicket, icon: Icons.confirmation_number, color: Colors.blue)),
                  ],
                );
              },
            );

            // 2. CASHIER CONTROL PORTAL (The Admin Control Section)
            Widget controlPortal = StreamBuilder<int>(
                stream: FirestoreService().getCurrentServingStream(),
                initialData: 100,
                builder: (context, snapshot) {
                  int serving = snapshot.data ?? 100;
                  return _CashierControlPanel(
                    currentServing: serving,
                    onCallNext: () => _callNext(serving),
                  );
                }
            );

            // 3. LEDGER & LISTS (Monitoring)
            Widget ledgerPanel = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Blockchain Ledger", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                StreamBuilder<List<Map<String, dynamic>>>(
                    stream: FirestoreService().getLedgerStream(),
                    initialData: const [],
                    builder: (context, ledgerSnap) {
                      final data = ledgerSnap.data ?? [];
                      return Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: Padding(padding: const EdgeInsets.all(16.0), child: LedgerTable(data: data))
                      );
                    }
                ),
              ],
            );

            Widget nextInLinePanel = StreamBuilder<List<Map<String, dynamic>>>(
                stream: FirestoreService().getLedgerStream(),
                initialData: const [],
                builder: (context, snapshot) {
                  final waitingList = (snapshot.data ?? []).where((item) => item['status'] == 'WAITING').toList();
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const PanelHeader(icon: Icons.people_outline, title: 'Next In Line'),
                    const SizedBox(height: 16),
                    if (waitingList.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(20), child: Text("No students in queue.", style: TextStyle(color: Colors.grey))))
                    else ...waitingList.map((item) => Padding(padding: const EdgeInsets.only(bottom: 12.0), child: QueueItem(ticket: item['ticket'].toString(), id: item['student_id'].toString()))),
                  ]);
                }
            );

            // MAIN LAYOUT COMPOSITION
            return Column(
              children: [
                dashboardStats,
                const SizedBox(height: 24),
                // The dedicated Control Portal
                controlPortal,
                const SizedBox(height: 24),

                if (isMobile)
                  Column(children: [ledgerPanel, const SizedBox(height: 24), nextInLinePanel])
                else
                  Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: ledgerPanel),
                        const SizedBox(width: 24),
                        Expanded(flex: 1, child: nextInLinePanel)
                      ]
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// --- NEW WIDGET: CASHIER CONTROL PORTAL ---
class _CashierControlPanel extends StatelessWidget {
  final int currentServing;
  final VoidCallback onCallNext;

  const _CashierControlPanel({required this.currentServing, required this.onCallNext});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      color: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppTheme.lpuRed.withOpacity(0.1), width: 1)
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          children: [
            // Left Side: Status / Title
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppTheme.lpuRed.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.admin_panel_settings_outlined, color: AppTheme.lpuRed),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Cashier Control Portal", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
                          Text("Queue Management", style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text("Currently Serving:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
                  Text("A-$currentServing", style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w800, color: AppTheme.textMain, height: 1.0)),
                ],
              ),
            ),

            // Right Side: The Control Action
            Expanded(
              child: Container(
                height: 100,
                padding: const EdgeInsets.only(left: 20),
                decoration: BoxDecoration(
                    border: Border(left: BorderSide(color: Colors.grey.shade200))
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton.icon(
                        onPressed: onCallNext,
                        icon: const Icon(Icons.campaign, size: 24),
                        label: const Text("CALL NEXT NUMBER", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.lpuRed,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            elevation: 4,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                        )
                    ),
                    const SizedBox(height: 8),
                    const Center(child: Text("Press to notify next student", style: TextStyle(fontSize: 10, color: AppTheme.textMuted, fontStyle: FontStyle.italic))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Simple internal widget for stats
class _DashboardCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _DashboardCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                Icon(icon, color: color, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      ),
    );
  }
}