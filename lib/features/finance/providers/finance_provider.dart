import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import '../models/transaction_model.dart';

class FinanceProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Transaction> _transactions = [];

  List<Transaction> get transactions => _transactions;

  FinanceProvider() {
    _init();
  }

  void _init() {
    _firestore.collection('transactions').snapshots().listen((snapshot) {
      _transactions = snapshot.docs.map((doc) => Transaction.fromMap(doc.data())).toList();
      notifyListeners();
    });
  }

  double get coffersBalance {
    double income = _transactions
        .where((Transaction t) =>
            (t.type == TransactionType.contribution ||
                t.type == TransactionType.fine ||
                t.type == TransactionType.loanRepayment ||
                t.type == TransactionType.goodwill) &&
            t.status == TransactionStatus.paid)
        .fold(0.0, (sum, Transaction t) => sum + t.amount);

    double expenses = _transactions
        .where((Transaction t) =>
            t.type == TransactionType.expense &&
            t.status == TransactionStatus.paid)
        .fold(0.0, (sum, Transaction t) => sum + t.amount);

    return income - expenses;
  }

  double get totalProjectFunds {
    double income = _transactions
        .where((Transaction t) =>
            t.type == TransactionType.projectFunding &&
            t.status == TransactionStatus.paid)
        .fold(0.0, (sum, Transaction t) => sum + t.amount);

    double expenses = _transactions
        .where((Transaction t) =>
            t.type == TransactionType.projectExpense &&
            t.status == TransactionStatus.paid)
        .fold(0.0, (sum, Transaction t) => sum + t.amount);

    return income - expenses;
  }

  double getProjectBalance(String projectId) {
    double income = _transactions
        .where((Transaction t) =>
            t.projectId == projectId &&
            t.type == TransactionType.projectFunding &&
            t.status == TransactionStatus.paid)
        .fold(0.0, (sum, Transaction t) => sum + t.amount);

    double expenses = _transactions
        .where((Transaction t) =>
            t.projectId == projectId &&
            t.type == TransactionType.projectExpense &&
            t.status == TransactionStatus.paid)
        .fold(0.0, (sum, Transaction t) => sum + t.amount);

    return income - expenses;
  }

  // Deprecated: Use coffersBalance or totalProjectFunds
  double get totalIncome => 0; 
  double get totalExpenses => 0;
  double get availableFunds => coffersBalance; // Default to coffers for backward compatibility

  Future<void> addTransaction(Transaction transaction) async {
    await _firestore.collection('transactions').doc(transaction.id).set(transaction.toMap());
  }

  Future<void> deleteTransaction(String id) async {
    await _firestore.collection('transactions').doc(id).delete();
  }

  Future<void> markAsPaid(String id) async {
    await _firestore.collection('transactions').doc(id).update({
      'status': TransactionStatus.paid.toString().split('.').last,
    });
  }
}
