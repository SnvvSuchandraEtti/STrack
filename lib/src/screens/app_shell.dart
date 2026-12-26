import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/strack_store.dart';
import 'attendance_screen.dart';
import 'dashboard_screen.dart';
import 'resources_screen.dart';
import 'schedule_notices_screen.dart';
import 'staff_portal_screen.dart';

class STrackShell extends StatefulWidget {
  const STrackShell({super.key});

  @override
  State<STrackShell> createState() => _STrackShellState();
}

class _STrackShellState extends State<STrackShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<STrackStore>();
    final isWide = MediaQuery.of(context).size.width >= 900;

    final pages = [
      DashboardScreen(
        onOpenAttendance: () => setState(() => _tab = 1),
        onOpenResources: () => setState(() => _tab = 2),
        onOpenNotices: () => setState(() => _tab = 3),
      ),
      const AttendanceScreen(),
      const ResourcesScreen(),
      const ScheduleNoticesScreen(),
      const StaffPortalScreen(),
    ];

    const destinations = [
      (Icons.dashboard_outlined, Icons.dashboard, 'Dashboard'),
      (Icons.calendar_month_outlined, Icons.calendar_month, 'Attendance'),
      (Icons.menu_book_outlined, Icons.menu_book, 'Study Vault'),
      (Icons.schedule_outlined, Icons.schedule, 'Timetable'),
      (Icons.admin_panel_settings_outlined, Icons.admin_panel_settings, 'Staff'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.school_outlined, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('STrack', style: TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: ActionChip(
              label: Text(_tab == 4 ? 'Staff View' : 'Student View'),
              avatar: Icon(_tab == 4 ? Icons.badge_outlined : Icons.person_outline, size: 16),
              onPressed: () {
                final nextTab = _tab == 4 ? 0 : 4;
                store.setRole(nextTab == 4 ? 'staff' : 'student');
                setState(() => _tab = nextTab);
              },
            ),
          ),
          IconButton(
            tooltip: store.darkMode ? 'Light mode' : 'Dark mode',
            onPressed: store.toggleTheme,
            icon: Icon(store.darkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF172638)
                : const Color(0xFFE2E8F0),
            child: const Text(
              'Student project prototype · Not an official university portal · Attendance & cohort data are fictional demo values.',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: isWide
                ? Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _tab,
                        onDestinationSelected: (i) => setState(() => _tab = i),
                        labelType: NavigationRailLabelType.all,
                        destinations: destinations
                            .map((d) => NavigationRailDestination(
                                  icon: Icon(d.$1),
                                  selectedIcon: Icon(d.$2),
                                  label: Text(d.$3),
                                ))
                            .toList(),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: pages[_tab]),
                    ],
                  )
                : pages[_tab],
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              destinations: destinations
                  .map((d) => NavigationDestination(
                        icon: Icon(d.$1),
                        selectedIcon: Icon(d.$2),
                        label: d.$3,
                      ))
                  .toList(),
            ),
    );
  }
}
