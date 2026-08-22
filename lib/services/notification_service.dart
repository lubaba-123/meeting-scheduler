import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/meeting.dart';

class NotificationService {
  NotificationService._internal();

  static final NotificationService instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const windowsSettings = WindowsInitializationSettings(
      appName: 'Meeting Scheduler',
      appUserModelId: 'NewTechSofts.MeetingScheduler',
      guid: '5d5c5f1e-9f2a-4b8a-9d3a-2a6b7c8d9e0f',
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      windows: windowsSettings,
    );

    await _plugin.initialize(settings: settings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestExactAlarmsPermission();

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      final granted = await androidImpl.requestNotificationsPermission();
      // ignore: avoid_print
      print('NOTIF DEBUG: Android permission granted = $granted');
      return granted ?? false;
    }

    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosImpl != null) {
      final granted = await iosImpl.requestPermissions(alert: true, badge: true, sound: true);
      return granted ?? false;
    }

    return true;
  }

  // Dart's String.hashCode is only guaranteed stable within a single
  // app run/isolate, not across restarts. Using it directly for notification
  // IDs could mean cancelForMeeting() silently fails to cancel an alarm
  // scheduled in a previous session. Use a deterministic FNV-1a hash instead
  // so IDs stay stable across restarts.
  int _stableHash(String input) {
    const int fnvPrime = 0x01000193;
    int hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * fnvPrime) & 0x7FFFFFFF;
    }
    return hash;
  }

  int _reminderId(String meetingId) => (_stableHash(meetingId) & 0x3FFFFFFF);
  int _alertId(String meetingId) => (_stableHash(meetingId) & 0x3FFFFFFF) + 1;

  Future<void> scheduleForMeeting(Meeting meeting) async {
    if (!_initialized) {
      // ignore: avoid_print
      print('NOTIF DEBUG: service not initialized, skipping schedule');
      return;
    }

    await cancelForMeeting(meeting.id);

    final now = DateTime.now();
    final reminderTime = meeting.startDateTime.subtract(meeting.reminder.offset);

    // ignore: avoid_print
    print('NOTIF DEBUG: now=$now, meetingStart=${meeting.startDateTime}, reminderTime=$reminderTime');

    if (reminderTime.isAfter(now)) {
      // ignore: avoid_print
      print('NOTIF DEBUG: scheduling reminder notification for $reminderTime');
      await _scheduleAt(
        id: _reminderId(meeting.id),
        title: 'Meeting Reminder',
        body: 'Your "${meeting.title}" is starting in ${meeting.reminder.shortLabel}.',
        dateTime: reminderTime,
      );
    } else {
      // ignore: avoid_print
      print('NOTIF DEBUG: reminder time already passed, skipped');
    }

    if (meeting.startDateTime.isAfter(now)) {
      // ignore: avoid_print
      print('NOTIF DEBUG: scheduling meeting-time alert for ${meeting.startDateTime}');
      await _scheduleAt(
        id: _alertId(meeting.id),
        title: 'Your Meeting Is Starting Now',
        body: meeting.title,
        dateTime: meeting.startDateTime,
      );
    } else {
      // ignore: avoid_print
      print('NOTIF DEBUG: meeting start already passed, skipped');
    }
  }

  Future<void> cancelForMeeting(String meetingId) async {
    if (!_initialized) return;
    await _plugin.cancel(id: _reminderId(meetingId));
    await _plugin.cancel(id: _alertId(meetingId));
  }

  Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'meeting_reminders_channel',
      'Meeting Reminders',
      channelDescription: 'Reminders and alerts for scheduled meetings',
      importance: Importance.high,
      priority: Priority.high,
    );
    const windowsDetails = WindowsNotificationDetails();
    const details = NotificationDetails(android: androidDetails, windows: windowsDetails);

    try {
      await _plugin.show(
        id: 999999,
        title: 'Test Notification',
        body: 'If you can see this, notifications are working!',
        notificationDetails: details,
      );
      // ignore: avoid_print
      print('NOTIF DEBUG: test notification show() succeeded');
    } catch (e) {
      // ignore: avoid_print
      print('NOTIF DEBUG: test notification FAILED -> $e');
    }
  }

  Future<void> _scheduleAt({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'meeting_reminders_channel',
      'Meeting Reminders',
      channelDescription: 'Reminders and alerts for scheduled meetings',
      importance: Importance.high,
      priority: Priority.high,
    );
    const windowsDetails = WindowsNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      windows: windowsDetails,
    );

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(dateTime, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      // ignore: avoid_print
      print('NOTIF DEBUG: successfully scheduled id=$id at $dateTime');
    } catch (e) {
      // ignore: avoid_print
      print('NOTIF DEBUG: FAILED to schedule id=$id -> $e');
    }
  }
}