import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/strack_models.dart';
import '../state/strack_store.dart';
import '../theme/app_theme.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  Color _colorFor(AttendanceStatus s) {
    switch (s) {
      case AttendanceStatus.present:
        return STrackTheme.emerald;
      case AttendanceStatus.absent:
        return STrackTheme.crimson;
      case AttendanceStatus.halfDay:
        return STrackTheme.amber;
      case AttendanceStatus.holiday:
        return const Color(0xFF64748B);
    }
  }

  void _editDay(DateTime day, AttendanceStatus current) {
    showDialog<void>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(DateFormat('EEE, MMM d, yyyy').format(day)),
        children: AttendanceStatus.values.map((st) {
          return SimpleDialogOption(
            onPressed: () {
              context.read<STrackStore>().setDayStatus(day, st);
              Navigator.pop(ctx);
            },
            child: Row(
              children: [
                CircleAvatar(radius: 10, backgroundColor: _colorFor(st)),
                const SizedBox(width: 12),
                Text(st.label, style: TextStyle(fontWeight: st == current ? FontWeight.w800 : FontWeight.w500)),
                const Spacer(),
                if (st == current) const Icon(Icons.check, size: 18),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<STrackStore>();
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday; // 1=Mon..7=Sun

    int pCount = 0, aCount = 0, hCount = 0, holCount = 0;
    for (var d = 1; d <= daysInMonth; d++) {
      final st = store.statusForDay(DateTime(_month.year, _month.month, d));
      if (st == AttendanceStatus.present) {
        pCount++;
      } else if (st == AttendanceStatus.absent) {
        aCount++;
      } else if (st == AttendanceStatus.halfDay) {
        hCount++;
      } else {
        holCount++;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Attendance Calendar', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(DateFormat('MMM yyyy').format(_month), style: const TextStyle(fontWeight: FontWeight.w700)),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text('Tap any day cell to update its demo status (persisted locally via shared_preferences).'),
        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _LegendChip('Present: $pCount', STrackTheme.emerald),
            _LegendChip('Absent: $aCount', STrackTheme.crimson),
            _LegendChip('Half-day: $hCount', STrackTheme.amber),
            _LegendChip('Holiday: $holCount', const Color(0xFF64748B)),
          ],
        ),
        const SizedBox(height: 14),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('Mon', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    Text('Tue', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    Text('Wed', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    Text('Thu', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    Text('Fri', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    Text('Sat', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    Text('Sun', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: (firstWeekday - 1) + daysInMonth,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (_, idx) {
                    if (idx < firstWeekday - 1) return const SizedBox.shrink();
                    final dayNum = idx - (firstWeekday - 1) + 1;
                    final date = DateTime(_month.year, _month.month, dayNum);
                    final st = store.statusForDay(date);
                    final color = _colorFor(st);
                    return InkWell(
                      onTap: () => _editDay(date, st),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: color.withValues(alpha: 0.55)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('$dayNum', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                            Text(st.short, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 10.5, color: color)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendChip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
    );
  }
}
