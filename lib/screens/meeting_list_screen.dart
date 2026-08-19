import 'package:flutter/material.dart';
import '../data/dummy_meetings.dart';
import '../theme/app_colors.dart';
import '../widgets/meeting_card.dart';
import 'create_meeting_screen.dart';
import 'meeting_details_screen.dart';

class MeetingListScreen extends StatefulWidget {
  const MeetingListScreen({super.key});

  @override
  State<MeetingListScreen> createState() => _MeetingListScreenState();
}

class _MeetingListScreenState extends State<MeetingListScreen> {
  Future<void> _openDetails(int index) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MeetingDetailsScreen(meeting: dummyMeetings[index])),
    );
    setState(() {});
  }

  Future<void> _openCreate() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CreateMeetingScreen()),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Meetings')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accent,
        onPressed: _openCreate,
        child: const Icon(Icons.add),
      ),
      body: dummyMeetings.isEmpty
          ? const Center(
              child: Text('No meetings scheduled yet', style: TextStyle(color: AppColors.textSecondary)),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              itemCount: dummyMeetings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return MeetingCard(
                  meeting: dummyMeetings[index],
                  onTap: () => _openDetails(index),
                );
              },
            ),
    );
  }
}