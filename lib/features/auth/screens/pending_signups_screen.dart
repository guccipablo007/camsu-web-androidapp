import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camsu_app/features/auth/providers/auth_provider.dart';
import 'package:camsu_app/core/constants.dart';

class PendingSignupsScreen extends StatelessWidget {
  const PendingSignupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pendingUsers = context.watch<AuthProvider>().pendingUsers;

    return Scaffold(
      appBar: AppBar(title: const Text('Pending Signups')),
      body: pendingUsers.isEmpty
          ? const Center(child: Text('No pending signups.'))
          : ListView.builder(
              itemCount: pendingUsers.length,
              itemBuilder: (context, index) {
                final user = pendingUsers[index];
                return Card(
                  margin: const EdgeInsets.all(8.0),
                  child: ListTile(
                    title: Text(user.name),
                    subtitle: Text('${user.email}\n${user.role.name}'),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed: () {
                            context.read<AuthProvider>().approveUser(user.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${user.name} approved')),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () {
                            context.read<AuthProvider>().rejectUser(user.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${user.name} rejected')),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
