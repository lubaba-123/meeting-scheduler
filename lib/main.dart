import 'package:flutter/material.dart';
import 'theme/app_colors.dart';
import 'screens/dashboard_screen.dart';
import 'data/dummy_meetings.dart';
import 'data/meeting_storage.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final savedMeetings = await MeetingStorage.load();
  if (savedMeetings.isNotEmpty) {
    dummyMeetings
      ..clear()
      ..addAll(savedMeetings);
  }

  await NotificationService.instance.init();
  await NotificationService.instance.requestPermission();

  for (final meeting in dummyMeetings) {
    await NotificationService.instance.scheduleForMeeting(meeting);
  }

  runApp(const MeetingSchedulerApp());
}

class MeetingSchedulerApp extends StatelessWidget {
  const MeetingSchedulerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meeting Scheduler',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.accent,
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.accent, width: 1.6),
          ),
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}