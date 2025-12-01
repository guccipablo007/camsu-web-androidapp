import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camsu_app/features/auth/providers/auth_provider.dart';
import 'package:camsu_app/features/auth/models/user_model.dart';
// import 'dart:io'; // Removed for Web compatibility

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final users = authProvider.users;
    final currentUser = authProvider.currentUser;
    final isAdmin = currentUser?.role == UserRole.admin;

    return Scaffold(
      appBar: AppBar(title: const Text('Members Directory')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundImage: user.avatarUrl != null
                    ? NetworkImage(user.avatarUrl!)
                    : null, // FileImage removed for Web compatibility
                child: user.avatarUrl == null ? Text(user.name[0]) : null,
              ),
              title: Text(user.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.email),
                  Text(user.phone),
                  if (!user.isActive)
                    const Text(
                      'INACTIVE',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(user.role.name.toUpperCase()),
                  if (isAdmin && user.id != currentUser?.id) ...[
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'delete') {
                          authProvider.deleteUser(user.id);
                        } else if (value == 'deactivate') {
                          authProvider.deactivateUser(user.id);
                        } else if (value == 'promote_secretary') {
                          authProvider.updateUserRole(user.id, UserRole.secretary);
                        } else if (value == 'demote_member') {
                          authProvider.updateUserRole(user.id, UserRole.member);
                        }
                      },
                      itemBuilder: (context) => [
                        if (user.role == UserRole.member)
                          const PopupMenuItem(
                            value: 'promote_secretary',
                            child: Text('Promote to Secretary'),
                          ),
                        if (user.role == UserRole.secretary)
                          const PopupMenuItem(
                            value: 'demote_member',
                            child: Text('Demote to Member'),
                          ),
                        const PopupMenuItem(
                          value: 'deactivate',
                          child: Text('Deactivate'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
