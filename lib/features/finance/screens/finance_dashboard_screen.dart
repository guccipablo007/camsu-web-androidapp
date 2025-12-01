import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/transaction_model.dart';
import 'package:camsu_app/features/auth/providers/auth_provider.dart';
import 'package:camsu_app/features/auth/models/user_model.dart';
import '../../../core/constants.dart';
import 'package:camsu_app/features/finance/screens/add_transaction_dialog.dart';
import 'package:intl/intl.dart';
import '../../projects/providers/project_provider.dart';
import '../../projects/models/project_model.dart';

class FinanceDashboardScreen extends StatelessWidget {
  const FinanceDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.watch<FinanceProvider>();
    final projectProvider = context.watch<ProjectProvider>();
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final user = context.watch<AuthProvider>().currentUser;
    final canEdit = user?.role == UserRole.admin || user?.role == UserRole.secretary;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.finance)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Coffers Card
            _buildSummaryCard(
              context,
              'Coffers (General Fund)',
              currencyFormat.format(financeProvider.coffersBalance),
              financeProvider.coffersBalance >= 0 ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 16),
            // Project Funds Card
            _buildSummaryCard(
              context,
              'Total Project Funds',
              currencyFormat.format(financeProvider.totalProjectFunds),
              Colors.blue,
            ),
            const SizedBox(height: 24),
            const Text(
              'Active Projects Financials',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: projectProvider.ongoingProjects.length,
              itemBuilder: (context, index) {
                final project = projectProvider.ongoingProjects[index];
                final balance = financeProvider.getProjectBalance(project.id);
                return Card(
                  child: ListTile(
                    title: Text(project.title),
                    subtitle: Text('Budget: ${currencyFormat.format(project.budget)}'),
                    trailing: Text(
                      'Available: ${currencyFormat.format(balance)}',
                      style: TextStyle(
                        color: balance >= 0 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Recent Transactions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: financeProvider.transactions.length,
              itemBuilder: (context, index) {
                final transaction = financeProvider.transactions[index];
                // Sort by date descending
                // Note: In a real app, sort the list in the provider
                return Card(
                  child: ListTile(
                    leading: Icon(
                      transaction.type == TransactionType.expense ||
                              transaction.type == TransactionType.projectExpense
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      color: transaction.type == TransactionType.expense ||
                              transaction.type == TransactionType.projectExpense
                          ? Colors.red
                          : Colors.green,
                    ),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(transaction.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        if (transaction.userId != null)
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) {
                              final member = auth.users.firstWhere(
                                (u) => u.id == transaction.userId,
                                orElse: () => User(id: '', name: 'Unknown', email: '', phone: '', address: '', role: UserRole.member, isActive: false),
                              );
                              return Text(
                                'Member: ${member.name}',
                                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                              );
                            },
                          ),
                      ],
                    ),
                    subtitle: Text(DateFormat.yMMMd().format(transaction.date)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              currencyFormat.format(transaction.amount),
                              style: TextStyle(
                                color: transaction.status == TransactionStatus.paid
                                    ? (transaction.type == TransactionType.expense ||
                                            transaction.type == TransactionType.projectExpense
                                        ? Colors.red
                                        : Colors.green)
                                    : Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              transaction.status.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                color: transaction.status == TransactionStatus.paid
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        if (canEdit)
                          PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'delete') {
                                financeProvider.deleteTransaction(transaction.id);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: canEdit
          ? FloatingActionButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const AddTransactionDialog(),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildSummaryCard(
      BuildContext context, String title, String amount, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: color.withOpacity(0.8),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              amount,
              style: TextStyle(
                fontSize: 24,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
