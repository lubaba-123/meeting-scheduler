import 'package:flutter/material.dart';

enum ReminderOption { min5, min10, min15, min30, hour1 }

extension ReminderOptionLabel on ReminderOption {
  String get label {
    switch (this) {
      case ReminderOption.min5:
        return '5 Minutes Before';
      case ReminderOption.min10:
        return '10 Minutes Before';
      case ReminderOption.min15:
        return '15 Minutes Before';
      case ReminderOption.min30:
        return '30 Minutes Before';
      case ReminderOption.hour1:
        return '1 Hour Before';
    }
  }

  Duration get offset {
    switch (this) {
      case ReminderOption.min5:
        return const Duration(minutes: 5);
      case ReminderOption.min10:
        return const Duration(minutes: 10);
      case ReminderOption.min15:
        return const Duration(minutes: 15);
      case ReminderOption.min30:
        return const Duration(minutes: 30);
      case ReminderOption.hour1:
        return const Duration(hours: 1);
    }
  }

  String get shortLabel {
    switch (this) {
      case ReminderOption.min5:
        return '5 minutes';
      case ReminderOption.min10:
        return '10 minutes';
      case ReminderOption.min15:
        return '15 minutes';
      case ReminderOption.min30:
        return '30 minutes';
      case ReminderOption.hour1:
        return '1 hour';
    }
  }
}

enum MeetingStatus { upcoming, startingSoon, inProgress, completed }

extension MeetingStatusLabel on MeetingStatus {
  String get label {
    switch (this) {
      case MeetingStatus.upcoming:
        return 'Upcoming';
      case MeetingStatus.startingSoon:
        return 'Starting Soon';
      case MeetingStatus.inProgress:
        return 'In Progress';
      case MeetingStatus.completed:
        return 'Completed';
    }
  }
}

class Meeting {
  final String id;
  String title;
  DateTime date;
  TimeOfDay startTime;
  TimeOfDay endTime;
  String location;
  String description;
  ReminderOption reminder;
  MeetingStatus status;

  Meeting({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.description,
    required this.reminder,
    this.status = MeetingStatus.upcoming,
  });

  DateTime get startDateTime =>
      DateTime(date.year, date.month, date.day, startTime.hour, startTime.minute);

  DateTime get endDateTime =>
      DateTime(date.year, date.month, date.day, endTime.hour, endTime.minute);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'startHour': startTime.hour,
      'startMinute': startTime.minute,
      'endHour': endTime.hour,
      'endMinute': endTime.minute,
      'location': location,
      'description': description,
      'reminder': reminder.index,
      'status': status.index,
    };
  }

  factory Meeting.fromJson(Map<String, dynamic> json) {
    return Meeting(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      startTime: TimeOfDay(hour: json['startHour'] as int, minute: json['startMinute'] as int),
      endTime: TimeOfDay(hour: json['endHour'] as int, minute: json['endMinute'] as int),
      location: json['location'] as String,
      description: json['description'] as String,
      reminder: ReminderOption.values[json['reminder'] as int],
      status: MeetingStatus.values[json['status'] as int],
    );
  }
}