import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../database/db_helper.dart';
import '../services/sms_service.dart';
import '../services/sms_parser.dart';

class TransactionProvider with ChangeNotifier {
  List<FinanceTransaction> _transactions = [];
  bool _isLoading = false;

  List<FinanceTransaction> get transactions => _transactions;
  bool get isLoading => _isLoading;

  double get totalIncome {
    return _transactions
        .where((t) => t.type == 'income')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get totalExpense {
    return _transactions
        .where((t) => t.type == 'expense')
        .fold(0.0, (sum, item) => sum + item.amount);
  }
  
  double get balance => totalIncome - totalExpense;

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();

    _transactions = await DatabaseHelper.instance.readAllTransactions();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> syncFromSMS() async {
    _isLoading = true;
    notifyListeners();

    final SMSService smsService = SMSService();
    final messages = await smsService.getMessages();

    if (messages.isNotEmpty) {
      // Clear current DB to avoid duplicates for simplicity, or we can use unique constraint on SMS date/body
      // For this simple implementation, we'll clear and recreate or just insert if not exists (too slow for 500 without batching).
      // Here, we just clear and reload.
      final db = await DatabaseHelper.instance.database;
      await db.delete('transactions'); // Reset table

      for (var msg in messages) {
        final parsed = SMSParser.parseSMS(msg.sender ?? 'Unknown', msg.body ?? '', msg.date ?? DateTime.now());
        if (parsed != null) {
          await DatabaseHelper.instance.create(parsed);
        }
      }
    }

    await loadTransactions();
  }
}
