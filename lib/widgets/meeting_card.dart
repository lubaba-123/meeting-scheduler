import 'package:flutter/material.dart';
import '../models/meeting.dart';
import '../theme/app_colors.dart';

class MeetingCard extends StatelessWidget {
  final Meeting meeting;
  final VoidCallback onTap;
  final bool highlighted;

  const MeetingCard({
    super.key,
    required this.meeting,
    required this.onTap,
    this.highlighted = false,
  });

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Color get _statusColor {
    switch (meeting.status) {
      case MeetingStatus.upcoming:
        return AppColors.accent;
      case MeetingStatus.startingSoon:
        return const Color(0xFFE0A100);
      case MeetingStatus.inProgress:
        return const Color(0xFF2E9E5B);
      case MeetingStatus.completed:
        return const Color(0xFF9B9B9B);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: highlighted ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: highlighted ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    meeting.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: highlighted ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (!highlighted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      meeting.status.label,
                      style: TextStyle(color: _statusColor, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.calendar_today_outlined,
                    size: 15, color: highlighted ? Colors.white70 : AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(
                  '${_formatDate(meeting.date)}  •  ${_formatTime(meeting.startTime)} - ${_formatTime(meeting.endTime)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: highlighted ? Colors.white70 : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.location_on_outlined,
                    size: 15, color: highlighted ? Colors.white70 : AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(
                  meeting.location,
                  style: TextStyle(
                    fontSize: 13,
                    color: highlighted ? Colors.white70 : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}