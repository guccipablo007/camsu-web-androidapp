enum TransactionType {
  contribution,
  fine,
  loanRepayment,
  goodwill,
  expense, // General expense from Coffers
  projectFunding, // Inflow to Project
  projectExpense, // Outflow from Project
}

enum TransactionStatus { paid, unpaid }

class Transaction {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final TransactionStatus status;
  final String? userId; // For member-specific transactions
  final String? projectId; // For project-specific transactions
  final String? reason;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.status,
    this.userId,
    this.projectId,
    this.reason,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'userId': userId,
      'projectId': projectId,
      'reason': reason,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      date: DateTime.parse(map['date']),
      type: TransactionType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => TransactionType.expense,
      ),
      status: TransactionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => TransactionStatus.unpaid,
      ),
      userId: map['userId'],
      projectId: map['projectId'],
      reason: map['reason'],
    );
  }
}
