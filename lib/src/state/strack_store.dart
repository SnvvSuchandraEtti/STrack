import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/seed_academic.dart';
import '../models/strack_models.dart';

class STrackStore extends ChangeNotifier {
  static const _kDarkKey = 'strack_dark_v2';
  static const _kRoleKey = 'strack_role_v2'; // student | staff
  static const _kBookmarkedKey = 'strack_bookmarks_v2';
  static const _kReviewedKey = 'strack_reviewed_v2';
  static const _kTasksKey = 'strack_tasks_v2';
  static const _kNoticesKey = 'strack_notices_v2';
  static const _kReadNoticesKey = 'strack_read_notices_v2';
  static const _kCohortKey = 'strack_cohort_v2';
  static const _kCalendarKey = 'strack_calendar_v2';

  bool _darkMode = false;
  String _role = 'student';
  final Set<String> _bookmarkedPdfs = {'iot-1', 'iot-4'};
  final Set<String> _reviewedPdfs = {'iot-1'};
  final Set<String> _readNotices = {};
  final List<AssignmentTask> _tasks = List.from(kSeedAssignments);
  final List<CampusNotice> _notices = List.from(kSeedNotices);
  final List<CohortStudent> _cohort = List.from(kSeedCohort);
  final Map<String, AttendanceStatus> _calendar = {};

  STrackStore() {
    // Seed realistic current month pattern
    final now = DateTime.now();
    for (var day = 1; day <= 28; day++) {
      final d = DateTime(now.year, now.month, day);
      final key = _dayKey(d);
      if (d.weekday == DateTime.sunday) {
        _calendar[key] = AttendanceStatus.holiday;
      } else if (day == 4 || day == 17) {
        _calendar[key] = AttendanceStatus.absent;
      } else if (day == 11) {
        _calendar[key] = AttendanceStatus.halfDay;
      } else {
        _calendar[key] = AttendanceStatus.present;
      }
    }
  }

  String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool get darkMode => _darkMode;
  String get role => _role;
  bool get isStaff => _role == 'staff';
  Set<String> get bookmarkedPdfs => Set.unmodifiable(_bookmarkedPdfs);
  Set<String> get reviewedPdfs => Set.unmodifiable(_reviewedPdfs);
  Set<String> get readNotices => Set.unmodifiable(_readNotices);
  List<AssignmentTask> get tasks => List.unmodifiable(_tasks);
  List<CampusNotice> get notices => List.unmodifiable(_notices);
  List<CohortStudent> get cohort => List.unmodifiable(_cohort);

  int get unreadNoticeCount =>
      _notices.where((n) => !_readNotices.contains(n.id)).length;

  int get totalAttended =>
      kSeedSubjects.fold(0, (s, x) => s + x.attended);

  int get totalClasses =>
      kSeedSubjects.fold(0, (s, x) => s + x.total);

  double get overallAttendancePct =>
      totalClasses == 0 ? 100 : (totalAttended / totalClasses) * 100;

  double get estimatedCgpa {
    final totalCredits = kSeedSubjects.fold(0, (s, x) => s + x.credits);
    if (totalCredits == 0) return 0;
    final weighted = kSeedSubjects.fold<double>(0, (s, x) => s + x.credits * x.gradePoint);
    return weighted / totalCredits;
  }

  int get totalCredits => kSeedSubjects.fold(0, (s, x) => s + x.credits);

  int get cohortAtRiskCount => _cohort.where((s) => s.pct < 75).length;

  double get cohortAveragePct =>
      _cohort.isEmpty ? 0 : _cohort.fold<double>(0, (s, x) => s + x.pct) / _cohort.length;

  AttendanceStatus statusForDay(DateTime d) {
    final existing = _calendar[_dayKey(d)];
    if (existing != null) return existing;
    return d.weekday == DateTime.sunday ? AttendanceStatus.holiday : AttendanceStatus.present;
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _darkMode = prefs.getBool(_kDarkKey) ?? false;
    _role = prefs.getString(_kRoleKey) ?? 'student';

    final bm = prefs.getStringList(_kBookmarkedKey);
    if (bm != null) _bookmarkedPdfs..clear()..addAll(bm);
    final rv = prefs.getStringList(_kReviewedKey);
    if (rv != null) _reviewedPdfs..clear()..addAll(rv);
    final rn = prefs.getStringList(_kReadNoticesKey);
    if (rn != null) _readNotices..clear()..addAll(rn);

    final tasksRaw = prefs.getString(_kTasksKey);
    if (tasksRaw != null) {
      final list = jsonDecode(tasksRaw) as List<dynamic>;
      _tasks
        ..clear()
        ..addAll(list.map((e) => AssignmentTask.fromJson(e as Map<String, dynamic>)));
    }

    final noticesRaw = prefs.getString(_kNoticesKey);
    if (noticesRaw != null) {
      final list = jsonDecode(noticesRaw) as List<dynamic>;
      _notices
        ..clear()
        ..addAll(list.map((e) => CampusNotice.fromJson(e as Map<String, dynamic>)));
    }

    final cohortRaw = prefs.getString(_kCohortKey);
    if (cohortRaw != null) {
      final list = jsonDecode(cohortRaw) as List<dynamic>;
      _cohort
        ..clear()
        ..addAll(list.map((e) => CohortStudent.fromJson(e as Map<String, dynamic>)));
    }

    final calRaw = prefs.getString(_kCalendarKey);
    if (calRaw != null) {
      final map = jsonDecode(calRaw) as Map<String, dynamic>;
      map.forEach((k, v) => _calendar[k] = AttendanceStatusX.fromCode(v.toString()));
    }

    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkKey, _darkMode);
    await prefs.setString(_kRoleKey, _role);
    await prefs.setStringList(_kBookmarkedKey, _bookmarkedPdfs.toList());
    await prefs.setStringList(_kReviewedKey, _reviewedPdfs.toList());
    await prefs.setStringList(_kReadNoticesKey, _readNotices.toList());
    await prefs.setString(_kTasksKey, jsonEncode(_tasks.map((e) => e.toJson()).toList()));
    await prefs.setString(_kNoticesKey, jsonEncode(_notices.map((e) => e.toJson()).toList()));
    await prefs.setString(_kCohortKey, jsonEncode(_cohort.map((e) => e.toJson()).toList()));
    await prefs.setString(
      _kCalendarKey,
      jsonEncode(_calendar.map((k, v) => MapEntry(k, v.code))),
    );
  }

  void toggleTheme() {
    _darkMode = !_darkMode;
    notifyListeners();
    _persist();
  }

  void setRole(String nextRole) {
    _role = nextRole == 'staff' ? 'staff' : 'student';
    notifyListeners();
    _persist();
  }

  void setDayStatus(DateTime day, AttendanceStatus status) {
    _calendar[_dayKey(day)] = status;
    notifyListeners();
    _persist();
  }

  void toggleBookmarkPdf(String id) {
    if (!_bookmarkedPdfs.remove(id)) _bookmarkedPdfs.add(id);
    notifyListeners();
    _persist();
  }

  void toggleReviewedPdf(String id) {
    if (!_reviewedPdfs.remove(id)) _reviewedPdfs.add(id);
    notifyListeners();
    _persist();
  }

  void toggleTask(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx < 0) return;
    _tasks[idx] = _tasks[idx].copyWith(completed: !_tasks[idx].completed);
    notifyListeners();
    _persist();
  }

  void addTask(String title, String subject, String dueDate) {
    _tasks.insert(
      0,
      AssignmentTask(
        id: 'as-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        subject: subject,
        dueDate: dueDate,
      ),
    );
    notifyListeners();
    _persist();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    _persist();
  }

  void markNoticeRead(String id) {
    _readNotices.add(id);
    notifyListeners();
    _persist();
  }

  void postNotice(String category, String title, String body) {
    _notices.insert(
      0,
      CampusNotice(
        id: 'n-${DateTime.now().millisecondsSinceEpoch}',
        category: category,
        title: title,
        body: body,
        dateLabel: 'Just now',
        author: 'Faculty Portal (Demo)',
      ),
    );
    notifyListeners();
    _persist();
  }

  void setCohortStatus(String rollId, String status) {
    final idx = _cohort.indexWhere((s) => s.rollId == rollId);
    if (idx < 0) return;
    _cohort[idx] = _cohort[idx].copyWith(todayStatus: status);
    notifyListeners();
    _persist();
  }

  void markAllCohortPresent() {
    for (var i = 0; i < _cohort.length; i++) {
      _cohort[i] = _cohort[i].copyWith(todayStatus: 'P');
    }
    notifyListeners();
    _persist();
  }
}
