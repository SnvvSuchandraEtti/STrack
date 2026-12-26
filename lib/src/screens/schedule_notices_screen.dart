import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/seed_academic.dart';
import '../state/strack_store.dart';
import '../theme/app_theme.dart';

class ScheduleNoticesScreen extends StatefulWidget {
  const ScheduleNoticesScreen({super.key});

  @override
  State<ScheduleNoticesScreen> createState() => _ScheduleNoticesScreenState();
}

class _ScheduleNoticesScreenState extends State<ScheduleNoticesScreen> {
  String _selectedDay = 'Mon';
  String _noticeCat = 'All';

  @override
  Widget build(BuildContext context) {
    final store = context.watch<STrackStore>();
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final daySlots = kSeedTimetable.where((s) => s.day == _selectedDay).toList();
    final filteredNotices = store.notices.where((n) => _noticeCat == 'All' || n.category == _noticeCat).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: [
        const Text('Weekly Timetable', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: days
              .map((d) => ChoiceChip(
                    label: Text(d),
                    selected: _selectedDay == d,
                    onSelected: (_) => setState(() => _selectedDay = d),
                  ))
              .toList(),
        ),
        const SizedBox(height: 10),
        ...daySlots.map(
          (slot) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Container(
                width: 58,
                padding: const EdgeInsets.symmetric(vertical: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(slot.time, style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
              ),
              title: Text(slot.subject, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${slot.room} · ${slot.kind}'),
              trailing: Chip(
                label: Text(slot.kind, style: const TextStyle(fontSize: 11)),
                backgroundColor: slot.kind == 'Lab'
                    ? STrackTheme.emerald.withValues(alpha: 0.14)
                    : null,
              ),
            ),
          ),
        ),
        const Divider(height: 36),

        const Text('Campus Notices', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: ['All', 'Exams', 'Circulars', 'Events']
              .map((c) => ChoiceChip(
                    label: Text(c),
                    selected: _noticeCat == c,
                    onSelected: (_) => setState(() => _noticeCat = c),
                  ))
              .toList(),
        ),
        const SizedBox(height: 10),
        ...filteredNotices.map((n) {
          final isRead = store.readNotices.contains(n.id);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Icon(
                isRead ? Icons.mark_email_read_outlined : Icons.mark_email_unread,
                color: isRead ? null : Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                n.title,
                style: TextStyle(fontWeight: isRead ? FontWeight.w600 : FontWeight.w800),
              ),
              subtitle: Text('${n.category} · ${n.author} · ${n.dateLabel}\n${n.body}'),
              isThreeLine: true,
              trailing: isRead
                  ? null
                  : TextButton(
                      onPressed: () => store.markNoticeRead(n.id),
                      child: const Text('Mark read'),
                    ),
            ),
          );
        }),
      ],
    );
  }
}
