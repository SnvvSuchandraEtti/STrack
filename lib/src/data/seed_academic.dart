import '../models/strack_models.dart';

const List<SubjectStat> kSeedSubjects = [
  SubjectStat(code: 'CS301', name: 'Operating Systems', faculty: 'Dr. R. Menon', attended: 34, total: 40, credits: 4, gradePoint: 9.0),
  SubjectStat(code: 'CS302', name: 'Database Management Systems', faculty: 'Prof. K. Rao', attended: 31, total: 36, credits: 4, gradePoint: 9.0),
  SubjectStat(code: 'CS303', name: 'Computer Networks', faculty: 'Dr. S. Iyer', attended: 26, total: 38, credits: 3, gradePoint: 8.0),
  SubjectStat(code: 'CS304', name: 'Internet of Things (NPTEL)', faculty: 'Prof. A. Verma', attended: 29, total: 32, credits: 3, gradePoint: 9.5),
  SubjectStat(code: 'CS305', name: 'Software Engineering', faculty: 'Prof. M. Das', attended: 28, total: 34, credits: 3, gradePoint: 8.5),
  SubjectStat(code: 'CS306L', name: 'DBMS & Web Lab', faculty: 'Dr. N. Kulkarni', attended: 22, total: 24, credits: 2, gradePoint: 10.0),
];

// Preserves all 12 real NPTEL IoT Google Drive PDF links from original lib/pdf.dart
const List<StudyResource> kNptelIotResources = [
  StudyResource(id: 'iot-1', week: 1, title: 'NPTEL IoT — Week 01', topic: 'Introduction to IoT & Sensing Basics', url: 'https://drive.google.com/file/d/1YTUMYUVkzBx1gkTFUoZmV_RVWdTZOJEx/view?usp=drive_link'),
  StudyResource(id: 'iot-2', week: 2, title: 'NPTEL IoT — Week 02', topic: 'IoT Networking & Communication', url: 'https://drive.google.com/file/d/1rUFQ8D77d_1DndhQOehOCYeA_mKQJss2/view?usp=drive_link'),
  StudyResource(id: 'iot-3', week: 3, title: 'NPTEL IoT — Week 03', topic: 'Sensor Nodes & Protocols', url: 'https://drive.google.com/file/d/1GggVbYyT4ab2uGVLUFtf72HXZAbflaVR/view?usp=drive_link'),
  StudyResource(id: 'iot-4', week: 4, title: 'NPTEL IoT — Week 04', topic: 'MQTT, CoAP & Application Layer', url: 'https://drive.google.com/file/d/1GcqQKnNWS9huugh6Qrsa4WXHqaW_Ts7x/view?usp=drive_link'),
  StudyResource(id: 'iot-5', week: 5, title: 'NPTEL IoT — Week 05', topic: 'Interoperability & Arduino Basics', url: 'https://drive.google.com/file/d/1WgfSizZ6AS4KC4EONSHqqeVSt47bbT14/view?usp=drive_link'),
  StudyResource(id: 'iot-6', week: 6, title: 'NPTEL IoT — Week 06', topic: 'Python & Raspberry Pi Integration', url: 'https://drive.google.com/file/d/1isR-xIIJSEiAWZRN9F8oKO17t2jLCgn5/view?usp=drive_link'),
  StudyResource(id: 'iot-7', week: 7, title: 'NPTEL IoT — Week 07', topic: 'Software-Defined IoT Networking', url: 'https://drive.google.com/file/d/1B5ciCLdJ7q8b9KsztlNDEJLhdB_9dF-a/view?usp=drive_link'),
  StudyResource(id: 'iot-8', week: 8, title: 'NPTEL IoT — Week 08', topic: 'Cloud Computing & IoT Platforms', url: 'https://drive.google.com/file/d/1zvoEjnvj1l5ESZmVawaBsIU-3cdwcfHH/view?usp=drive_link'),
  StudyResource(id: 'iot-9', week: 9, title: 'NPTEL IoT — Week 09', topic: 'Sensor Cloud & Fog Computing', url: 'https://drive.google.com/file/d/12wd85C4q8EmCH8PtUWvfVD2FCcg5i-zL/view?usp=drive_link'),
  StudyResource(id: 'iot-10', week: 10, title: 'NPTEL IoT — Week 10', topic: 'Smart Cities & Connected Homes', url: 'https://drive.google.com/file/d/10YRn9EuRLlRtkWWsrYxACu0IiZIjG-Rv/view?usp=drive_link'),
  StudyResource(id: 'iot-11', week: 11, title: 'NPTEL IoT — Week 11', topic: 'Smart Grid & Industrial IoT', url: 'https://drive.google.com/file/d/1MKnOR4HOSBMhGEB6nV3VUrBQ4LXHn7JE/view?usp=drive_link'),
  StudyResource(id: 'iot-12', week: 12, title: 'NPTEL IoT — Week 12', topic: 'Data Analytics & Case Studies', url: 'https://drive.google.com/file/d/17eK3nIY-jszmcLRgqktM0JSJdw2ChvrL/view?usp=drive_link'),
];

const List<AssignmentTask> kSeedAssignments = [
  AssignmentTask(id: 'as-1', title: 'CPU Scheduling Simulation Report', subject: 'Operating Systems', dueDate: 'Due Mar 04'),
  AssignmentTask(id: 'as-2', title: 'BCNF Normalization Worksheet', subject: 'DBMS', dueDate: 'Due Mar 06'),
  AssignmentTask(id: 'as-3', title: 'MQTT Broker Architecture Diagram', subject: 'IoT (NPTEL)', dueDate: 'Due Mar 09'),
  AssignmentTask(id: 'as-4', title: 'Subnetting & CIDR Practice Set', subject: 'Computer Networks', dueDate: 'Due Mar 12', completed: true),
];

const List<CampusNotice> kSeedNotices = [
  CampusNotice(
    id: 'n-1',
    category: 'Exams',
    title: 'Mid-Semester Assessment Schedule (Demo)',
    body: 'Sample notice: Theory assessments for CS301–CS305 run Monday to Friday, 09:30–11:30. Bring student ID card.',
    dateLabel: '2 days ago',
    author: 'Exam Cell (Demo)',
  ),
  CampusNotice(
    id: 'n-2',
    category: 'Circulars',
    title: '75% Attendance Review Checkpoint',
    body: 'Sample notice: Students below 75% in any core subject should meet their faculty advisor before the next review cycle.',
    dateLabel: '4 days ago',
    author: 'Academic Office (Demo)',
  ),
  CampusNotice(
    id: 'n-3',
    category: 'Events',
    title: 'Weekend IoT & Flutter Build Jam',
    body: 'Sample notice: Open student club workshop covering MQTT telemetry dashboards and Flutter Web deployment.',
    dateLabel: '1 week ago',
    author: 'Maker Club (Demo)',
  ),
];

const List<CohortStudent> kSeedCohort = [
  CohortStudent(rollId: 'DEMO-001', name: 'Aarav Sharma', attended: 36, total: 40),
  CohortStudent(rollId: 'DEMO-002', name: 'Ananya Nair', attended: 38, total: 40),
  CohortStudent(rollId: 'DEMO-003', name: 'Rohan Verma', attended: 27, total: 40, todayStatus: 'A'),
  CohortStudent(rollId: 'DEMO-004', name: 'Meera Iyer', attended: 34, total: 40),
  CohortStudent(rollId: 'DEMO-005', name: 'Kabir Reddy', attended: 28, total: 40),
  CohortStudent(rollId: 'DEMO-006', name: 'Diya Patel', attended: 39, total: 40),
  CohortStudent(rollId: 'DEMO-007', name: 'Nikhil Rao', attended: 31, total: 40, todayStatus: 'H'),
  CohortStudent(rollId: 'DEMO-008', name: 'Ishita Sen', attended: 35, total: 40),
  CohortStudent(rollId: 'DEMO-009', name: 'Vikram Joshi', attended: 26, total: 40, todayStatus: 'A'),
  CohortStudent(rollId: 'DEMO-010', name: 'Sneha Pillai', attended: 37, total: 40),
];

const List<TimetableSlot> kSeedTimetable = [
  TimetableSlot(day: 'Mon', time: '09:30', subject: 'Operating Systems', room: 'Hall 204', kind: 'Lecture'),
  TimetableSlot(day: 'Mon', time: '11:00', subject: 'Computer Networks', room: 'Hall 208', kind: 'Lecture'),
  TimetableSlot(day: 'Mon', time: '14:00', subject: 'DBMS & Web Lab', room: 'Lab C-3', kind: 'Lab'),
  TimetableSlot(day: 'Tue', time: '09:30', subject: 'DBMS', room: 'Hall 202', kind: 'Lecture'),
  TimetableSlot(day: 'Tue', time: '11:00', subject: 'IoT (NPTEL)', room: 'Seminar B', kind: 'Seminar'),
  TimetableSlot(day: 'Wed', time: '10:00', subject: 'Software Engineering', room: 'Hall 204', kind: 'Lecture'),
  TimetableSlot(day: 'Wed', time: '14:00', subject: 'Operating Systems', room: 'Hall 204', kind: 'Lecture'),
  TimetableSlot(day: 'Thu', time: '09:30', subject: 'Computer Networks', room: 'Hall 208', kind: 'Lecture'),
  TimetableSlot(day: 'Thu', time: '11:00', subject: 'DBMS', room: 'Hall 202', kind: 'Lecture'),
  TimetableSlot(day: 'Fri', time: '09:30', subject: 'IoT (NPTEL)', room: 'Lab C-1', kind: 'Lab'),
  TimetableSlot(day: 'Fri', time: '13:30', subject: 'Software Engineering', room: 'Hall 204', kind: 'Lecture'),
  TimetableSlot(day: 'Sat', time: '10:00', subject: 'Project Review Clinic', room: 'Studio 1', kind: 'Seminar'),
];
