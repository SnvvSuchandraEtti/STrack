enum AttendanceStatus { present, absent, halfDay, holiday }

extension AttendanceStatusX on AttendanceStatus {
  String get label {
    switch (this) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.halfDay:
        return 'Half-day';
      case AttendanceStatus.holiday:
        return 'Holiday';
    }
  }

  String get short {
    switch (this) {
      case AttendanceStatus.present:
        return 'P';
      case AttendanceStatus.absent:
        return 'A';
      case AttendanceStatus.halfDay:
        return 'H';
      case AttendanceStatus.holiday:
        return '—';
    }
  }

  String get code => name;

  static AttendanceStatus fromCode(String? code) {
    switch (code) {
      case 'absent':
        return AttendanceStatus.absent;
      case 'halfDay':
        return AttendanceStatus.halfDay;
      case 'holiday':
        return AttendanceStatus.holiday;
      default:
        return AttendanceStatus.present;
    }
  }
}

class SubjectStat {
  final String code;
  final String name;
  final String faculty;
  final int attended;
  final int total;
  final int credits;
  final double gradePoint;

  const SubjectStat({
    required this.code,
    required this.name,
    required this.faculty,
    required this.attended,
    required this.total,
    required this.credits,
    required this.gradePoint,
  });

  double get pct => total == 0 ? 100 : (attended / total) * 100;

  /// Positive = classes you can safely skip while staying >= 75%.
  /// Negative = consecutive classes needed to reach 75%.
  int get marginAt75 {
    if (total == 0) return 0;
    if (pct >= 75) {
      return ((attended / 0.75) - total).floor();
    }
    return -((0.75 * total - attended) / 0.25).ceil();
  }
}

class StudyResource {
  final String id;
  final int week;
  final String title;
  final String topic;
  final String url;

  const StudyResource({
    required this.id,
    required this.week,
    required this.title,
    required this.topic,
    required this.url,
  });
}

class AssignmentTask {
  final String id;
  final String title;
  final String subject;
  final String dueDate;
  final bool completed;

  const AssignmentTask({
    required this.id,
    required this.title,
    required this.subject,
    required this.dueDate,
    this.completed = false,
  });

  AssignmentTask copyWith({bool? completed}) => AssignmentTask(
        id: id,
        title: title,
        subject: subject,
        dueDate: dueDate,
        completed: completed ?? this.completed,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'dueDate': dueDate,
        'completed': completed,
      };

  factory AssignmentTask.fromJson(Map<String, dynamic> json) => AssignmentTask(
        id: json['id'] as String,
        title: json['title'] as String,
        subject: json['subject'] as String? ?? 'General',
        dueDate: json['dueDate'] as String? ?? 'TBD',
        completed: json['completed'] as bool? ?? false,
      );
}

class CampusNotice {
  final String id;
  final String category; // Exams | Events | Circulars
  final String title;
  final String body;
  final String dateLabel;
  final String author;

  const CampusNotice({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.dateLabel,
    required this.author,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'title': title,
        'body': body,
        'dateLabel': dateLabel,
        'author': author,
      };

  factory CampusNotice.fromJson(Map<String, dynamic> json) => CampusNotice(
        id: json['id'] as String,
        category: json['category'] as String? ?? 'Circulars',
        title: json['title'] as String,
        body: json['body'] as String? ?? '',
        dateLabel: json['dateLabel'] as String? ?? '',
        author: json['author'] as String? ?? 'Academic Office',
      );
}

class CohortStudent {
  final String rollId;
  final String name;
  final int attended;
  final int total;
  final String todayStatus; // P | A | H

  const CohortStudent({
    required this.rollId,
    required this.name,
    required this.attended,
    required this.total,
    this.todayStatus = 'P',
  });

  double get pct => total == 0 ? 100 : (attended / total) * 100;

  CohortStudent copyWith({String? todayStatus}) => CohortStudent(
        rollId: rollId,
        name: name,
        attended: attended,
        total: total,
        todayStatus: todayStatus ?? this.todayStatus,
      );

  Map<String, dynamic> toJson() => {
        'rollId': rollId,
        'name': name,
        'attended': attended,
        'total': total,
        'todayStatus': todayStatus,
      };

  factory CohortStudent.fromJson(Map<String, dynamic> json) => CohortStudent(
        rollId: json['rollId'] as String,
        name: json['name'] as String,
        attended: (json['attended'] as num).toInt(),
        total: (json['total'] as num).toInt(),
        todayStatus: json['todayStatus'] as String? ?? 'P',
      );
}

class TimetableSlot {
  final String day;
  final String time;
  final String subject;
  final String room;
  final String kind; // Lecture | Lab | Seminar

  const TimetableSlot({
    required this.day,
    required this.time,
    required this.subject,
    required this.room,
    required this.kind,
  });
}
