import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_model.dart';

class AttendanceProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<AttendanceRecord> _records = [];

  AttendanceProvider() {
    _init();
  }

  void _init() {
    _firestore.collection('attendance').snapshots().listen((snapshot) {
      _records = snapshot.docs.map((doc) => AttendanceRecord.fromMap(doc.data())).toList();
      notifyListeners();
    });
  }

  List<AttendanceRecord> getRecordsForMeeting(String meetingId) {
    return _records.where((r) => r.meetingId == meetingId).toList();
  }

  Future<void> markAttendance(String meetingId, String userId, String userName, AttendanceStatus status) async {
    // Check if record exists
    final existingRecord = _records.firstWhere(
      (r) => r.meetingId == meetingId && r.userId == userId,
      orElse: () => AttendanceRecord(id: '', meetingId: '', userId: '', userName: '', status: AttendanceStatus.absent),
    );

    if (existingRecord.id.isNotEmpty) {
      // Update
      await _firestore.collection('attendance').doc(existingRecord.id).update({
        'status': status.toString().split('.').last,
      });
    } else {
      // Create
      final newRecord = AttendanceRecord(
        id: DateTime.now().toString(), // In real app, let Firestore generate ID
        meetingId: meetingId,
        userId: userId,
        userName: userName,
        status: status,
      );
      // Let's use a generated ID for better practice
      final docRef = _firestore.collection('attendance').doc();
      final recordWithId = AttendanceRecord(
        id: docRef.id,
        meetingId: meetingId,
        userId: userId,
        userName: userName,
        status: status,
      );
      await docRef.set(recordWithId.toMap());
    }
  }
}
