import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/meeting_provider.dart';
import 'package:camsu_app/features/auth/providers/auth_provider.dart';
import 'package:camsu_app/features/auth/models/user_model.dart';
import '../../../core/constants.dart';
import 'package:camsu_app/features/meetings/screens/add_meeting_dialog.dart';
import 'package:camsu_app/features/meetings/screens/add_minutes_dialog.dart';
import 'package:intl/intl.dart';

class MeetingsScreen extends StatelessWidget {
  const MeetingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final meetings = context.watch<MeetingProvider>().meetings;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.meetings)),
      body: ListView.builder(
        itemCount: meetings.length,
        itemBuilder: (context, index) {
          final meeting = meetings[index];
          return Card(
            margin: const EdgeInsets.all(8.0),
            child: ExpansionTile(
              title: Text(meeting.title),
              subtitle: Text(DateFormat.yMMMd().format(meeting.date)),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Minutes:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        meeting.hasMinutes
                            ? meeting.minutes
                            : 'No minutes recorded yet.',
                        style: const TextStyle(fontStyle: FontStyle.italic),
                      ),
                      if (!meeting.hasMinutes &&
                          (context.watch<AuthProvider>().currentUser?.role == UserRole.admin ||
                              context.watch<AuthProvider>().currentUser?.role == UserRole.secretary))
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AddMinutesDialog(meetingId: meeting.id),
                              );
                            },
                            child: const Text('Add Minutes'),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: (context.watch<AuthProvider>().currentUser?.role == UserRole.admin ||
              context.watch<AuthProvider>().currentUser?.role == UserRole.secretary)
          ? FloatingActionButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const AddMeetingDialog(),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
