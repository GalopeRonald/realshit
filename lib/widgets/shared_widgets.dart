import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

// --- RED BACKGROUND SHAPE ---
// Recreates the red geometric background shape from login/register.html
class RedBackgroundShape extends StatelessWidget {
  const RedBackgroundShape({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: PentagonalClipper(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.65,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFA80000), Color(0xFF600000)],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: DotPatternPainter())),
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Text(
                  'LPU MANILA',
                  style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 40, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PentagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height * 0.8);
    path.lineTo(size.width * 0.5, size.height);
    path.lineTo(0, size.height * 0.8);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.1);
    const double space = 30;
    for (double x = 0; x < size.width; x += space) {
      for (double y = 0; y < size.height; y += space) {
        canvas.drawCircle(Offset(x, y), 2, paint);
      }
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// --- PORTAL HOME HELPERS ---
class PortalCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;
  final bool isWide;

  const PortalCard({super.key, required this.title, required this.description, required this.icon, required this.iconColor, required this.bgColor, required this.onTap, this.isWide = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isWide ? double.infinity : 220,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: isWide ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Container(
                  width: isWide ? 48 : 60, height: isWide ? 48 : 60,
                  decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
                  child: Icon(icon, size: isWide ? 24 : 30, color: iconColor),
                ),
                if (isWide) const SizedBox(width: 16),
                Flexible(
                  child: Column(
                    crossAxisAlignment: isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
                      const SizedBox(height: 4),
                      Text(description, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted), textAlign: isWide ? TextAlign.left : TextAlign.center),
                    ],
                  ),
                ),
                if (isWide) const Spacer(),
                if (isWide) const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFFcbd5e0))
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- CASHIER VIEW HELPERS ---

class LedgerTable extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const LedgerTable({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.0),
        1: FlexColumnWidth(1.2),
        2: FlexColumnWidth(2.0),
        3: FlexColumnWidth(1.0),
      },
      children: [
        // Header Row
        TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
          children: const [
            _TableCell(text: 'TICKET', isHeader: true),
            _TableCell(text: 'STUDENT ID', isHeader: true),
            _TableCell(text: 'PROOF (HASH)', isHeader: true),
            _TableCell(text: 'STATUS', isHeader: true),
          ],
        ),
        // Data Rows
        ...data.map((item) => TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade50, width: 1))),
          children: [
            _TableCell(text: item['ticket'], fontWeight: FontWeight.w600),
            _TableCell(text: item['student_id']), // FIX APPLIED HERE: Use student_id
            _TableCell(child: _HashLink(hash: item['hash'])),
            _TableCell(child: _StatusBadge(status: item['status'])),
          ],
        )).toList(),
      ],
    );
  }
}

class _TableCell extends StatelessWidget {
  final String? text;
  final Widget? child;
  final bool isHeader;
  final FontWeight fontWeight;
  final double verticalPadding;

  const _TableCell({this.text, this.child, this.isHeader = false, this.fontWeight = FontWeight.w500, this.verticalPadding = 16.0});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isHeader ? 12.0 : verticalPadding, horizontal: 4),
      child: child ?? Text(
        text!,
        style: TextStyle(
          color: isHeader ? AppTheme.textMuted : AppTheme.textMain,
          fontSize: isHeader ? 11 : 14,
          fontWeight: isHeader ? FontWeight.w700 : fontWeight,
          letterSpacing: isHeader ? 0.5 : 0,
        ),
      ),
    );
  }
}

class _HashLink extends StatelessWidget {
  final String hash;
  const _HashLink({required this.hash});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFebf8ff), borderRadius: BorderRadius.circular(6)),
      child: Text(hash, style: const TextStyle(fontFamily: 'monospace', color: AppTheme.info, fontSize: 12, overflow: TextOverflow.ellipsis)),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final bool isServed = status == 'SERVED';
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isServed ? const Color(0xFFf0fff4) : const Color(0xFFfffaf0),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          status,
          style: TextStyle(
            color: isServed ? const Color(0xFF38a169) : const Color(0xFFd69e2e),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class PanelHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const PanelHeader({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.textMain),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textMain)),
      ],
    );
  }
}

class QueueItem extends StatelessWidget {
  final String ticket;
  final String id;
  const QueueItem({super.key, required this.ticket, required this.id});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ticket, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textMain)),
                const SizedBox(height: 4),
                Text(id, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: const Text('WAITING', style: TextStyle(fontSize: 10, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

// --- ADMIN VIEW HELPERS ---
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? valueSub;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Color? valueColor;

  const StatCard({super.key, required this.label, required this.value, required this.icon, required this.iconBg, required this.iconColor, this.valueSub, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textMuted, letterSpacing: 0.5)),
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, size: 16, color: iconColor),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: valueColor ?? AppTheme.textMain)),
                if (valueSub != null)
                  Text(valueSub!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.success)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  final String title;
  final String desc;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  const ActionButton({super.key, required this.title, required this.desc, required this.icon, required this.iconColor, required this.iconBg, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textMain)),
                    Text(desc, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  ],
                ),
              ],
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFFcbd5e0)),
          ],
        ),
      ),
    );
  }
}

class AuditLogTable extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const AuditLogTable({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2.0),
        1: FlexColumnWidth(1.5),
        2: FlexColumnWidth(2.0),
        3: FlexColumnWidth(1.5),
      },
      children: [
        // Header Row
        TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
          children: const [
            _TableCell(text: 'ACTION', isHeader: true, verticalPadding: 12),
            _TableCell(text: 'USER', isHeader: true, verticalPadding: 12),
            _TableCell(text: 'TIME', isHeader: true, verticalPadding: 12),
            _TableCell(text: 'STATUS', isHeader: true, verticalPadding: 12),
          ],
        ),
        // Data Rows
        ...data.map((item) => TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade50, width: 1))),
          children: [
            _TableCell(text: item['action'], fontWeight: FontWeight.w600),
            _TableCell(text: item['user']),
            _TableCell(text: item['time']),
            _TableCell(child: _PillBadge(status: item['status'])),
          ],
        )).toList(),
      ],
    );
  }
}

class _PillBadge extends StatelessWidget {
  final String status;
  const _PillBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isSuccess = status == 'Success';
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSuccess ? const Color(0xFFf0fff4) : const Color(0xFFfff5f5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          status,
          style: TextStyle(
            color: isSuccess ? const Color(0xFF276749) : const Color(0xFFc53030),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}