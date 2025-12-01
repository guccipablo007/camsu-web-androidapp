import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/attendance_provider.dart';
import '../../meetings/providers/meeting_provider.dart';
import 'package:camsu_app/features/auth/providers/auth_provider.dart';
import 'package:camsu_app/features/auth/models/user_model.dart';
import '../../../core/constants.dart';
import '../models/attendance_model.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  String? _selectedMeetingId;

  @override
  Widget build(BuildContext context) {
    final meetings = context.watch<MeetingProvider>().meetings;
    final attendanceProvider = context.watch<AttendanceProvider>();
    final authProvider = context.watch<AuthProvider>();
    final allUsers = authProvider.users;
    final currentUserRole = authProvider.currentUser?.role;
    final canEdit = currentUserRole == UserRole.admin || currentUserRole == UserRole.secretary;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Select Meeting'),
              value: _selectedMeetingId,
              items: meetings.map((m) {
                return DropdownMenuItem(
                  value: m.id,
                  child: Text(m.title),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedMeetingId = value;
                });
              },
            ),
            const SizedBox(height: 24),
            if (_selectedMeetingId != null) ...[
              Expanded(
                child: ListView.builder(
                  itemCount: allUsers.length,
                  itemBuilder: (context, index) {
                    final user = allUsers[index];
                    final records = attendanceProvider.getRecordsForMeeting(_selectedMeetingId!);
                    final recordIndex = records.indexWhere((r) => r.userId == user.id);
                    
                    AttendanceStatus currentStatus;
                    if (recordIndex != -1) {
                      currentStatus = records[recordIndex].status;
                    } else {
                      currentStatus = AttendanceStatus.absent; 
                    }

                    return ListTile(
                      title: Text(user.name),
                      subtitle: Text(user.role.name.toUpperCase()),
                      trailing: canEdit
                          ? DropdownButton<AttendanceStatus>(
                              value: currentStatus,
                              items: AttendanceStatus.values.map((status) {
                                return DropdownMenuItem(
                                  value: status,
                                  child: Text(status.name.toUpperCase()),
                                );
                              }).toList(),
                              onChanged: (newStatus) {
                                if (newStatus != null) {
                                  attendanceProvider.markAttendance(
                                    _selectedMeetingId!,
                                    user.id,
                                    user.name,
                                    newStatus,
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Marked ${user.name} as ${newStatus.name}')),
                                  );
                                }
                              },
                            )
                          : Text(
                              currentStatus.name.toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: currentStatus == AttendanceStatus.present
                                    ? Colors.green
                                    : (currentStatus == AttendanceStatus.onLeave
                                        ? Colors.orange
                                        : Colors.red),
                              ),
                            ),
                    );
                  },
                ),
              ),
            ] else
              const Center(child: Text('Please select a meeting to view/take attendance.')),
          ],
        ),
      ),
    );
  }
}
