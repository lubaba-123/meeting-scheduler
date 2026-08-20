import 'package:flutter/material.dart';
import '../data/dummy_meetings.dart';
import '../data/meeting_storage.dart';
import '../models/meeting.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';

class CreateMeetingScreen extends StatefulWidget {
  final Meeting? existingMeeting;

  const CreateMeetingScreen({super.key, this.existingMeeting});

  @override
  State<CreateMeetingScreen> createState() => _CreateMeetingScreenState();
}

class _CreateMeetingScreenState extends State<CreateMeetingScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _locationController;
  late TextEditingController _notesController;

  DateTime? _date;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  ReminderOption _reminder = ReminderOption.min15;

  bool get _isEditing => widget.existingMeeting != null;

  @override
  void initState() {
    super.initState();
    final m = widget.existingMeeting;
    _titleController = TextEditingController(text: m?.title ?? '');
    _locationController = TextEditingController(text: m?.location ?? '');
    _notesController = TextEditingController(text: m?.description ?? '');
    _date = m?.date;
    _startTime = m?.startTime;
    _endTime = m?.endTime;
    _reminder = m?.reminder ?? ReminderOption.min15;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) setState(() => _startTime = picked);
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) setState(() => _endTime = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null || _startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date, start time and end time')),
      );
      return;
    }

    final startMinutes = _startTime!.hour * 60 + _startTime!.minute;
    final endMinutes = _endTime!.hour * 60 + _endTime!.minute;
    if (endMinutes <= startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time')),
      );
      return;
    }

    Meeting savedMeeting;

    if (_isEditing) {
      final meeting = widget.existingMeeting!;
      meeting.title = _titleController.text.trim();
      meeting.date = _date!;
      meeting.startTime = _startTime!;
      meeting.endTime = _endTime!;
      meeting.location = _locationController.text.trim();
      meeting.description = _notesController.text.trim();
      meeting.reminder = _reminder;
      savedMeeting = meeting;
    } else {
      final meeting = Meeting(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        date: _date!,
        startTime: _startTime!,
        endTime: _endTime!,
        location: _locationController.text.trim(),
        description: _notesController.text.trim(),
        reminder: _reminder,
        status: MeetingStatus.upcoming,
      );
      dummyMeetings.add(meeting);
      savedMeeting = meeting;
    }

    await MeetingStorage.save(dummyMeetings);
    await NotificationService.instance.scheduleForMeeting(savedMeeting);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isEditing ? 'Meeting updated successfully' : 'Meeting saved successfully')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Meeting' : 'Create Meeting')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const _Label('Meeting Title'),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'e.g. Team Meeting'),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Meeting title is required' : null,
            ),
            const SizedBox(height: 18),
            const _Label('Meeting Date'),
            _PickerField(
              icon: Icons.calendar_today_outlined,
              value: _date == null ? 'Select date' : _formatDate(_date!),
              onTap: _pickDate,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('Start Time'),
                      _PickerField(
                        icon: Icons.access_time,
                        value: _startTime == null ? 'Start' : _formatTime(_startTime!),
                        onTap: _pickStartTime,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('End Time'),
                      _PickerField(
                        icon: Icons.access_time_filled,
                        value: _endTime == null ? 'End' : _formatTime(_endTime!),
                        onTap: _pickEndTime,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const _Label('Meeting Location'),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(hintText: 'e.g. Office / Online'),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Location is required' : null,
            ),
            const SizedBox(height: 18),
            const _Label('Description / Notes'),
            TextFormField(
              controller: _notesController,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Add notes or agenda details'),
            ),
            const SizedBox(height: 18),
            const _Label('Meeting Reminder'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: ReminderOption.values.map((option) {
                final selected = _reminder == option;
                return ChoiceChip(
                  label: Text(option.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _reminder = option),
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.surface,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: selected ? AppColors.accent : AppColors.border),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(_isEditing ? 'Update Meeting' : 'Save Meeting'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  final IconData icon;
  final String value;
  final VoidCallback onTap;

  const _PickerField({required this.icon, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.accent),
            const SizedBox(width: 10),
            Expanded(child: Text(value, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary))),
          ],
        ),
      ),
    );
  }
}