import 'package:flutter/material.dart';
import '../models/project_model.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:camsu_app/features/auth/providers/auth_provider.dart';
import 'package:camsu_app/features/auth/models/user_model.dart';
import 'package:camsu_app/features/finance/screens/add_transaction_dialog.dart';
import '../../projects/providers/project_provider.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final Project project;

  const ProjectDetailsScreen({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final user = context.watch<AuthProvider>().currentUser;
    final canEdit = user?.role == UserRole.admin || user?.role == UserRole.secretary;

    return Scaffold(
      appBar: AppBar(
        title: Text(project.title),
        actions: [
          if (canEdit)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') {
                  if (user?.role == UserRole.admin) {
                     context.read<ProjectProvider>().deleteProject(project.id);
                     Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Only Admins can delete projects.')),
                    );
                  }
                } else if (value == 'toggle_status') {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Update Status'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: ProjectStatus.values.map((status) {
                          return ListTile(
                            title: Text(status.name.toUpperCase()),
                            onTap: () {
                              context.read<ProjectProvider>().updateProjectStatus(project.id, status);
                              Navigator.pop(context);
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  );
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'toggle_status',
                  child: Text('Update Status'),
                ),
                if (user?.role == UserRole.admin)
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
              ],
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              project.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            _buildDetailRow('Budget', currencyFormat.format(project.budget)),
            _buildDetailRow('Collected', currencyFormat.format(project.collected)),
            _buildDetailRow('Disbursed', currencyFormat.format(project.disbursed)),
            const SizedBox(height: 24),
            const Text(
              'Disbursements',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            // TODO: List disbursements
            const SizedBox(height: 24),
            if (canEdit)
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => const AddTransactionDialog(), 
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Disburse Funds'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}
