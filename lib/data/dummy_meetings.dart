import 'package:flutter/material.dart';
import '../models/meeting.dart';

final List<Meeting> dummyMeetings = [
  Meeting(
    id: 'm1',
    title: 'Team Standup',
    date: DateTime.now(),
    startTime: const TimeOfDay(hour: 10, minute: 0),
    endTime: const TimeOfDay(hour: 10, minute: 30),
    location: 'Office / Online',
    description: 'Daily sync on sprint progress and blockers.',
    reminder: ReminderOption.min10,
    status: MeetingStatus.upcoming,
  ),
  Meeting(
    id: 'm2',
    title: 'Client Presentation',
    date: DateTime.now(),
    startTime: const TimeOfDay(hour: 16, minute: 0),
    endTime: const TimeOfDay(hour: 17, minute: 0),
    location: 'Zoom',
    description: 'Present Q3 roadmap to the client stakeholders.',
    reminder: ReminderOption.min30,
    status: MeetingStatus.upcoming,
  ),
  Meeting(
    id: 'm3',
    title: 'Design Review',
    date: DateTime.now().add(const Duration(days: 1)),
    startTime: const TimeOfDay(hour: 11, minute: 0),
    endTime: const TimeOfDay(hour: 11, minute: 45),
    location: 'Conference Room A',
    description: 'Review the new dashboard UI before development handoff.',
    reminder: ReminderOption.min15,
    status: MeetingStatus.upcoming,
  ),
];