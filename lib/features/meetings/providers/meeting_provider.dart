import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meeting_model.dart';

class MeetingProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Meeting> _meetings = [];

  List<Meeting> get meetings => _meetings;

  MeetingProvider() {
    _init();
  }

  void _init() {
    _firestore.collection('meetings').snapshots().listen((snapshot) {
      _meetings = snapshot.docs.map((doc) => Meeting.fromMap(doc.data())).toList();
      notifyListeners();
    });
  }

  Future<void> addMeeting(Meeting meeting) async {
    await _firestore.collection('meetings').doc(meeting.id).set(meeting.toMap());
  }

  Future<void> updateMinutes(String id, String minutes) async {
    await _firestore.collection('meetings').doc(id).update({
      'minutes': minutes,
      'hasMinutes': true,
    });
  }

  Future<void> addMinutes(String id, String minutes) async {
    await updateMinutes(id, minutes);
  }

  Future<void> deleteMeeting(String id) async {
    await _firestore.collection('meetings').doc(id).delete();
  }
}
