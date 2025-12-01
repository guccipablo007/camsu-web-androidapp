import 'package:flutter/material.dart';
import '../models/announcement_model.dart';

class AnnouncementProvider with ChangeNotifier {
  final List<Announcement> _announcements = [
    // Dummy data
    Announcement(
      id: '1',
      title: 'General Meeting',
      content: 'The monthly general meeting will be held on Sunday at 10 AM.',
      date: DateTime.now().subtract(const Duration(days: 1)),
      authorId: '1',
      authorName: 'System Admin',
    ),
    Announcement(
      id: '2',
      title: 'Community Cleanup',
      content: 'Please join us for the community cleanup drive this Saturday.',
      date: DateTime.now().subtract(const Duration(days: 3)),
      authorId: '2',
      authorName: 'Secretary',
    ),
  ];

  List<Announcement> get announcements => _announcements;

  void addAnnouncement(Announcement announcement) {
    _announcements.insert(0, announcement);
    notifyListeners();
  }
}
