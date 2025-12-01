import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/transaction_model.dart';
import '../../projects/providers/project_provider.dart';
import 'package:camsu_app/features/auth/providers/auth_provider.dart';
import 'package:intl/intl.dart';

class AddTransactionDialog extends StatefulWidget {
  const AddTransactionDialog({super.key});

  @override
  State<AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<AddTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _dateController = TextEditingController();
  
  TransactionType _type = TransactionType.contribution;
  TransactionStatus _status = TransactionStatus.paid;
  String? _selectedProjectId;
  String? _selectedUserId;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat.yMMMd().format(_selectedDate);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat.yMMMd().format(picked);
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final amount = double.tryParse(_amountController.text) ?? 0.0;
      final transaction = Transaction(
        id: DateTime.now().toString(),
        title: _titleController.text,
        amount: amount,
        date: _selectedDate,
        type: _type,
        status: _status,
        projectId: _selectedProjectId,
        userId: _selectedUserId,
      );

      context.read<FinanceProvider>().addTransaction(transaction);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final projects = context.read<ProjectProvider>().ongoingProjects;
    final users = context.read<AuthProvider>().users;
    
    final isProjectTransaction = _type == TransactionType.projectFunding ||
        _type == TransactionType.projectExpense;
    
    final isMemberTransaction = _type == TransactionType.contribution ||
        _type == TransactionType.fine ||
        _type == TransactionType.loanRepayment;

    return AlertDialog(
      title: const Text('Add Transaction'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: _pickDate,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TransactionType>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: TransactionType.values.map((type) {
                  String label = type.name.toUpperCase();
                  if (type == TransactionType.projectFunding) label = 'PROJECT FUNDING';
                  if (type == TransactionType.projectExpense) label = 'PROJECT EXPENSE';
                  if (type == TransactionType.loanRepayment) label = 'LOAN REPAYMENT';
                  return DropdownMenuItem(
                    value: type,
                    child: Text(label),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _type = value!;
                    if (!isProjectTransaction) _selectedProjectId = null;
                    if (!isMemberTransaction) _selectedUserId = null;
                  });
                },
              ),
              if (isProjectTransaction) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedProjectId,
                  decoration: const InputDecoration(labelText: 'Select Project'),
                  items: projects.map((project) {
                    return DropdownMenuItem(
                      value: project.id,
                      child: Text(project.title),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedProjectId = value;
                    });
                  },
                  validator: (value) {
                    if (isProjectTransaction && value == null) {
                      return 'Please select a project';
                    }
                    return null;
                  },
                ),
              ],
              if (isMemberTransaction) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedUserId,
                  decoration: const InputDecoration(labelText: 'Select Member'),
                  items: users.map((user) {
                    return DropdownMenuItem(
                      value: user.id,
                      child: Text(user.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedUserId = value;
                    });
                  },
                  validator: (value) {
                    if (isMemberTransaction && value == null) {
                      return 'Please select a member';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 16),
              DropdownButtonFormField<TransactionStatus>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: TransactionStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _status = value!;
                  });
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
