import 'package:flutter/material.dart';
import '../data/dummy_meetings.dart';
import '../models/meeting.dart';
import '../theme/app_colors.dart';
import '../widgets/meeting_card.dart';
import 'create_meeting_screen.dart';
import 'meeting_details_screen.dart';
import 'meeting_list_screen.dart';
import 'calendar_screen.dart';
import '../services/notification_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _formatFullDate(DateTime date) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  Future<void> _openCreateMeeting() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CreateMeetingScreen()),
    );
    setState(() {});
  }

  Future<void> _openDetails(Meeting meeting) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MeetingDetailsScreen(meeting: meeting)),
    );
    setState(() {});
  }

  Future<void> _openAllMeetings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MeetingListScreen()),
    );
    setState(() {});
  }

  Future<void> _openCalendar() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CalendarScreen()),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final todayMeetings = dummyMeetings.where((m) => _isToday(m.date)).toList();
    final upcomingMeetings = dummyMeetings.where((m) => !_isToday(m.date)).toList();
    final Meeting? nextMeeting = dummyMeetings.isNotEmpty ? dummyMeetings.first : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meeting Scheduler'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () => NotificationService.instance.showTestNotification(),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: _openCalendar,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateMeeting,
        backgroundColor: AppColors.accent,
        icon: const Icon(Icons.add),
        label: const Text('Add Meeting'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          Text(
            _formatFullDate(DateTime.now()),
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.event_available_outlined,
                  label: "Today's Meetings",
                  value: '${todayMeetings.length}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.event_note_outlined,
                  label: 'Total Meetings',
                  value: '${dummyMeetings.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          if (nextMeeting != null) ...[
            const _SectionTitle('Next Meeting'),
            MeetingCard(meeting: nextMeeting, highlighted: true, onTap: () => _openDetails(nextMeeting)),
            const SizedBox(height: 28),
          ],
          _SectionTitle("Today's Meetings", trailing: 'See All', onTrailingTap: _openAllMeetings),
          if (todayMeetings.isEmpty)
            const _EmptyText('No meetings scheduled for today')
          else
            ...todayMeetings.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MeetingCard(meeting: m, onTap: () => _openDetails(m)),
              ),
            ),
          const SizedBox(height: 16),
          _SectionTitle('Upcoming Meetings', trailing: 'See All', onTrailingTap: _openAllMeetings),
          if (upcomingMeetings.isEmpty)
            const _EmptyText('No upcoming meetings')
          else
            ...upcomingMeetings.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MeetingCard(meeting: m, onTap: () => _openDetails(m)),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.accent, size: 20),
          ),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;

  const _SectionTitle(this.title, {this.trailing, this.onTrailingTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          if (trailing != null)
            GestureDetector(
              onTap: onTrailingTap,
              child: Text(
                trailing!,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.accent),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyText extends StatelessWidget {
  final String text;
  const _EmptyText(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
    );
  }
}