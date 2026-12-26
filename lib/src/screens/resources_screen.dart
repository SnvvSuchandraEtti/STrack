import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/seed_academic.dart';
import '../state/strack_store.dart';
import '../theme/app_theme.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  String _query = '';
  bool _onlyBookmarked = false;

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open external PDF link.')),
      );
    }
  }

  void _addTaskDialog() {
    final titleCtrl = TextEditingController();
    final subjCtrl = TextEditingController(text: 'Operating Systems');
    final dueCtrl = TextEditingController(text: 'Due next week');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Assignment Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Task title')),
            const SizedBox(height: 10),
            TextField(controller: subjCtrl, decoration: const InputDecoration(labelText: 'Subject')),
            const SizedBox(height: 10),
            TextField(controller: dueCtrl, decoration: const InputDecoration(labelText: 'Due date')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              context.read<STrackStore>().addTask(
                    titleCtrl.text.trim(),
                    subjCtrl.text.trim().isEmpty ? 'General' : subjCtrl.text.trim(),
                    dueCtrl.text.trim().isEmpty ? 'TBD' : dueCtrl.text.trim(),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<STrackStore>();
    final q = _query.trim().toLowerCase();
    final pdfs = kNptelIotResources.where((r) {
      if (_onlyBookmarked && !store.bookmarkedPdfs.contains(r.id)) return false;
      if (q.isEmpty) return true;
      return r.title.toLowerCase().includes(q) || r.topic.toLowerCase().includes(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Assignments Checklist', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            FilledButton.tonalIcon(
              onPressed: _addTaskDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New Task'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...store.tasks.map(
          (t) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: CheckboxListTile(
              value: t.completed,
              onChanged: (_) => store.toggleTask(t.id),
              title: Text(
                t.title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  decoration: t.completed ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text('${t.subject} · ${t.dueDate}'),
              secondary: IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                tooltip: 'Delete task',
                onPressed: () => store.deleteTask(t.id),
              ),
            ),
          ),
        ),
        const Divider(height: 36),

        const Text('NPTEL IoT Study Vault (12 Weeks)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(
          'All 12 original Google Drive study links preserved from lib/pdf.dart. Track review progress locally.',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: 12),

        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 280,
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Filter by week or topic...',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            FilterChip(
              label: const Text('Bookmarked only'),
              selected: _onlyBookmarked,
              onSelected: (v) => setState(() => _onlyBookmarked = v),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (pdfs.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No study PDFs match your filter.'),
            ),
          )
        else
          ...pdfs.map((r) {
            final bookmarked = store.bookmarkedPdfs.contains(r.id);
            final reviewed = store.reviewedPdfs.contains(r.id);
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: reviewed
                      ? STrackTheme.emerald.withValues(alpha: 0.16)
                      : Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                  child: Text(
                    'W${r.week}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: reviewed ? STrackTheme.emerald : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(r.topic),
                trailing: Wrap(
                  spacing: 4,
                  children: [
                    IconButton(
                      tooltip: reviewed ? 'Mark unreviewed' : 'Mark reviewed',
                      onPressed: () => store.toggleReviewedPdf(r.id),
                      icon: Icon(
                        reviewed ? Icons.check_circle : Icons.check_circle_outline,
                        color: reviewed ? STrackTheme.emerald : null,
                      ),
                    ),
                    IconButton(
                      tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark',
                      onPressed: () => store.toggleBookmarkPdf(r.id),
                      icon: Icon(
                        bookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: bookmarked ? STrackTheme.amber : null,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Open Drive PDF',
                      onPressed: () => _openUrl(r.url),
                      icon: const Icon(Icons.open_in_new),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

extension _StringContains on String {
  bool includes(String other) => contains(other);
}
