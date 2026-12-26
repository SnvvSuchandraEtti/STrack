import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/strack_store.dart';
import '../theme/app_theme.dart';

class StaffPortalScreen extends StatefulWidget {
  const StaffPortalScreen({super.key});

  @override
  State<StaffPortalScreen> createState() => _StaffPortalScreenState();
}

class _StaffPortalScreenState extends State<StaffPortalScreen> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  String _category = 'Circulars';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _publishNotice() {
    if (_titleCtrl.text.trim().isEmpty || _bodyCtrl.text.trim().isEmpty) return;
    context.read<STrackStore>().postNotice(
          _category,
          _titleCtrl.text.trim(),
          _bodyCtrl.text.trim(),
        );
    _titleCtrl.clear();
    _bodyCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Announcement posted to the Student Portal feed!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<STrackStore>();
    final students = store.cohort;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Faculty & Staff Console (Demo)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(
                  'Replaces the legacy "Coming Soon" screen with live roll-call attendance marking and announcement publishing synced locally with the Student Portal.',
                  style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72)),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Chip(label: Text('Cohort: ${students.length} demo students')),
                    Chip(label: Text('Avg Attendance: ${store.cohortAveragePct.toStringAsFixed(1)}%')),
                    Chip(
                      label: Text('Below 75%: ${store.cohortAtRiskCount}'),
                      backgroundColor: store.cohortAtRiskCount > 0 ? STrackTheme.crimson.withValues(alpha: 0.14) : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Daily Roll Call (Anonymized)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            TextButton.icon(
              onPressed: () {
                store.markAllCohortPresent();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Marked all demo students Present (P)')),
                );
              },
              icon: const Icon(Icons.done_all, size: 18),
              label: const Text('Mark All Present'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...students.map((st) {
          final isRisk = st.pct < 75;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: (isRisk ? STrackTheme.crimson : STrackTheme.emerald).withValues(alpha: 0.14),
                child: Text(
                  st.rollId.substring(st.rollId.length - 2),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: isRisk ? STrackTheme.crimson : STrackTheme.emerald),
                ),
              ),
              title: Text(st.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${st.rollId} · ${st.attended}/${st.total} (${st.pct.toStringAsFixed(1)}%)'),
              trailing: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'P', label: Text('P')),
                  ButtonSegment(value: 'H', label: Text('H')),
                  ButtonSegment(value: 'A', label: Text('A')),
                ],
                selected: {st.todayStatus},
                onSelectionChanged: (set) => store.setCohortStatus(st.rollId, set.first),
              ),
            ),
          );
        }),
        const Divider(height: 36),

        const Text('Post Announcement to Students', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category', isDense: true),
                  items: ['Circulars', 'Exams', 'Events']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v ?? 'Circulars'),
                ),
                const SizedBox(height: 10),
                TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Notice headline')),
                const SizedBox(height: 10),
                TextField(controller: _bodyCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Message body')),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _publishNotice,
                  icon: const Icon(Icons.campaign_outlined),
                  label: const Text('Publish Demo Notice'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
