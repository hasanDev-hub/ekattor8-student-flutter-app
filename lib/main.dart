import 'package:ekattor8_student_app/screen/attendance.dart';
import 'package:ekattor8_student_app/screen/book.dart';
import 'package:ekattor8_student_app/screen/exams.dart';
import 'package:ekattor8_student_app/screen/fee.dart';
import 'package:ekattor8_student_app/screen/home.dart';
import 'package:ekattor8_student_app/screen/issue_book.dart';
import 'package:ekattor8_student_app/screen/login.dart';
import 'package:ekattor8_student_app/screen/profile.dart';
import 'package:ekattor8_student_app/screen/routine.dart';
import 'package:ekattor8_student_app/screen/subject.dart';
import 'package:ekattor8_student_app/screen/syllabus.dart';
import 'package:ekattor8_student_app/screen/teachers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'screen/marks.dart';
import 'screen/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FlutterDownloader.initialize(
    debug:
        true, // optional: set to false to disable printing logs to console (default: true)
    ignoreSsl:
        true, // option: set to false to disable working with http links (default: false)
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ekattor 8',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Poppins'),
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const ProfilePage(),
        '/exam': (context) => const ExamsPage(),
        '/marks': (context) => const MarksPage(),
        '/fee': (context) => const FeePage(),
        '/attendance': (context) => const AttendancePage(),
        '/routine': (context) => const RoutinePage(),
        '/syllabus': (context) => const SyllabusPage(),
        '/subject': (context) => const SubjectPage(),
        '/teachers': (context) => const TeachersPage(),
        '/book': (context) => const BookPage(),
        '/issued_book': (context) => const IssueBookPage(),
      },
    );
  }
}
