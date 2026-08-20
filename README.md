# Meeting Scheduler & Reminder App

A Flutter mobile application built for the **Mobile App Development Internship (Task 02)** at **New Tech Softs**. The app lets users schedule meetings, view them on a dashboard and calendar, and receive reminder and meeting-time notifications.

## Features

- **Dashboard** — today's date, meeting stats, highlighted next meeting, today's and upcoming meetings
- **Create / Edit Meeting** — title, date, start & end time, location, notes, and reminder selection
- **Meeting List** — all scheduled meetings in one place
- **Meeting Details** — full meeting info with Edit, Delete, and Change Reminder actions
- **Calendar View** — month view with date markers for days that have meetings
- **Local Data Storage** — meetings persist across app restarts using `shared_preferences`
- **Reminder & Notification System** — local notifications for reminders (5/10/15/30 min or 1 hour before) and a meeting-time alert, with automatic rescheduling on edit and cancellation on delete

## Tech Stack

- **Flutter** (Dart)
- `shared_preferences` — local data persistence
- `flutter_local_notifications` — reminder and alert notifications
- `timezone` — accurate notification scheduling

## Project Structure

```
lib/
├── main.dart
├── models/
│   └── meeting.dart
├── data/
│   ├── dummy_meetings.dart
│   └── meeting_storage.dart
├── services/
│   └── notification_service.dart
├── theme/
│   └── app_colors.dart
├── widgets/
│   └── meeting_card.dart
└── screens/
    ├── dashboard_screen.dart
    ├── create_meeting_screen.dart
    ├── meeting_list_screen.dart
    ├── meeting_details_screen.dart
    └── calendar_screen.dart
```

## Getting Started

1. Clone the repository
2. Install dependencies:
   ```
   flutter pub get
   ```
3. Run the app on an emulator or physical device:
   ```
   flutter run
   ```

## Notes

- Reminder notifications require notification permission to be granted on first launch.
- Notification delivery timing may vary slightly on some Android OEM devices (e.g. Samsung) due to OEM-specific background/battery restrictions on scheduled alarms. Core notification scheduling, permission handling, and delivery have been implemented and verified working (instant notifications and scheduled notifications both fire successfully under normal conditions).

## Author

**Lubaba-Tul-Qubra**
Intern ID: NTS/INT/2026/003
Mobile App Development Internship — New Tech Softs