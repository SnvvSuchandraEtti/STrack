import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/seed_academic.dart';
import '../state/strack_store.dart';
import '../theme/app_theme.dart';

class AttendanceGauge extends StatelessWidget {
  final double percentage;

  const AttendanceGauge({super.key, required this.percentage});

  @override
  Widget build(BuildContext context) {
    final color = percentage >= 75
        ? STrackTheme.emerald
        : percentage >= 68
            ? STrackTheme.amber
            : STrackTheme.crimson;

    return SizedBox(
      width: 112,
      height: 112,
      child: CustomPaint(
        painter: _GaugePainter(
          pct: (percentage / 100).clamp(0, 1),
          activeColor: color,
          trackColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: color),
              ),
              const Text('Overall', style: TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double pct;
  final Color activeColor;
  final Color trackColor;

  _GaugePainter({required this.pct, required this.activeColor, required this.trackColor});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final rect = const Offset(stroke / 2, stroke / 2) & Size(size.width - stroke, size.height - stroke);
    final bgPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final fgPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 2, false, bgPaint);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * pct, false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.pct != pct || old.activeColor != activeColor || old.trackColor != trackColor;
}

class DashboardScreen extends StatelessWidget {
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenResources;
  final VoidCallback onOpenNotices;

  const DashboardScreen({
    super.key,
    required this.onOpenAttendance,
    required this.onOpenResources,
    required this.onOpenNotices,
  });

  @override
  Widget build(BuildContext context) {
    final store = context.watch<STrackStore>();
    final overall = store.overallAttendancePct;
    final pendingTasks = store.tasks.where((t) => !t.completed).toList();
    final lowSubjects = kSeedSubjects.where((s) => s.pct < 75).toList();
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: [
        // Welcome hero card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Wrap(
              spacing: 20,
              runSpacing: 16,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'STUDENT PORTAL · DEMO SEMESTER V',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: scheme.primary, letterSpacing: 0.5),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Demo Student Overview',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Roll DEMO-CSE-01 · ${store.totalAttended}/${store.totalClasses} classes attended · Estimated CGPA ${store.estimatedCgpa.toStringAsFixed(2)} (${store.totalCredits} credits)',
                        style: TextStyle(fontSize: 13.5, color: scheme.onSurface.withValues(alpha: 0.72)),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: onOpenAttendance,
                            icon: const Icon(Icons.event_available, size: 18),
                            label: const Text('Attendance & 75% Calc'),
                          ),
                          OutlinedButton.icon(
                            onPressed: onOpenResources,
                            icon: const Icon(Icons.menu_book_outlined, size: 18),
                            label: const Text('NPTEL IoT Vault (12)'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                AttendanceGauge(percentage: overall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        if (lowSubjects.isNotEmpty)
          Card(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF2D1B1B)
                : const Color(0xFFFEF2F2),
            child: ListTile(
              leading: const Icon(Icons.warning_amber_rounded, color: STrackTheme.crimson),
              title: Text(
                '${lowSubjects.length} subject below 75% threshold',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                lowSubjects.map((s) => '${s.name} (${s.pct.toStringAsFixed(1)}% · need ${s.marginAt75.abs()} consecutive classes)').join('\n'),
              ),
              trailing: TextButton(onPressed: onOpenAttendance, child: const Text('Inspect')),
            ),
          ),
        const SizedBox(height: 14),

        // KPI Row
        LayoutBuilder(builder: (_, c) {
          final cards = [
            _KpiCard('Est. CGPA', store.estimatedCgpa.toStringAsFixed(2), Icons.school_outlined, scheme.primary),
            _KpiCard('Pending Tasks', '${pendingTasks.length}', Icons.assignment_outlined, STrackTheme.amber),
            _KpiCard('IoT PDFs Reviewed', '${store.reviewedPdfs.length} / ${kNptelIotResources.length}', Icons.picture_as_pdf_outlined, STrackTheme.emerald),
            _KpiCard('Unread Notices', '${store.unreadNoticeCount}', Icons.campaign_outlined, STrackTheme.crimson),
          ];
          if (c.maxWidth < 700) {
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.9,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: cards,
            );
          }
          return Row(
            children: cards
                .map((card) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: card,
                      ),
                    ))
                .toList(),
          );
        }),
        const SizedBox(height: 20),

        // Subject Attendance Predictor
        const Text('Subject Attendance & Safe-Skip Margin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        ...kSeedSubjects.map((s) {
          final pct = s.pct;
          final margin = s.marginAt75;
          final barColor = pct >= 75 ? STrackTheme.emerald : STrackTheme.crimson;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(s.code, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: scheme.primary)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700))),
                      Text('${pct.toStringAsFixed(1)}%', style: TextStyle(fontWeight: FontWeight.w900, color: barColor)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: (pct / 100).clamp(0, 1),
                      minHeight: 7,
                      color: barColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${s.attended}/${s.total} classes · ${s.faculty}', style: TextStyle(fontSize: 12, color: scheme.onSurface.withValues(alpha: 0.65))),
                      Text(
                        margin >= 0 ? 'Can skip $margin class(es)' : 'Attend next ${margin.abs()} to reach 75%',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: margin >= 0 ? STrackTheme.emerald : STrackTheme.crimson),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),

        // Latest notice preview
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Latest Campus Notice', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            TextButton(onPressed: onOpenNotices, child: const Text('All notices')),
          ],
        ),
        if (store.notices.isNotEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: Text(store.notices.first.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${store.notices.first.category} · ${store.notices.first.dateLabel}\n${store.notices.first.body}'),
              isThreeLine: true,
              onTap: onOpenNotices,
            ),
          ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
