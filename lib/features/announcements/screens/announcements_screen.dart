import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/announcement_provider.dart';
import 'package:camsu_app/features/auth/providers/auth_provider.dart';
import 'package:camsu_app/features/auth/models/user_model.dart';
import '../../../core/constants.dart';
import 'package:camsu_app/features/announcements/screens/add_announcement_dialog.dart';
import 'package:intl/intl.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final announcements = context.watch<AnnouncementProvider>().announcements;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.announcements)),
      body: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: announcements.length,
        itemBuilder: (context, index) {
          final announcement = announcements[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    announcement.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    announcement.content,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'By: ${announcement.authorName}',
                        style: const TextStyle(fontStyle: FontStyle.italic),
                      ),
                      Text(
                        DateFormat.yMMMd().add_jm().format(announcement.date),
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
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
                  builder: (context) => const AddAnnouncementDialog(),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
