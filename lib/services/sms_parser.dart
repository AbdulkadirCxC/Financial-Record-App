import '../models/transaction.dart';

class SMSParser {
  // Extract transaction from SMS body
  static FinanceTransaction? parseSMS(String sender, String body, DateTime date) {
    if (body.isEmpty) return null;
    
    final lowerBody = body.toLowerCase();
    
    // Check if it's a financial transaction alert
    bool isDebit = lowerBody.contains('debited') || lowerBody.contains('sent to') || lowerBody.contains('paid');
    bool isCredit = lowerBody.contains('credited') || lowerBody.contains('received') || lowerBody.contains('added');
    
    if (!isDebit && !isCredit) return null;
    
    String type = isDebit ? 'expense' : 'income';
    
    // Extract amount
    double? amount = _extractAmount(lowerBody);
    if (amount == null || amount <= 0) return null;
    
    return FinanceTransaction(
      sender: sender,
      amount: amount,
      type: type,
      date: date,
      body: body,
    );
  }

  static double? _extractAmount(String text) {
    // Basic regex for typical currencies: e.g., $50.00, 50 USD, Rs. 500, 50.00
    // Try to find amount prefixed or suffixed with common currencies or simply digits after keywords like amt, amount, rs, \$
    final regex = RegExp(r'(?:rs\.?|inr|\$|usd|ksh|amount)\s*([\d,]+\.?\d*)', caseSensitive: false);
    final match = regex.firstMatch(text);
    
    if (match != null && match.groupCount >= 1) {
      String cleanAmount = match.group(1)!.replaceAll(',', '');
      return double.tryParse(cleanAmount);
    }
    
    // Fallback if just generic numbers appear around debited/credited
    final fallbackRegex = RegExp(r'(debited|credited|received|paid).*?(?:rs\.?|inr|\$|usd|ksh)?\s*([\d,]+\.?\d*)', caseSensitive: false);
    final fallbackMatch = fallbackRegex.firstMatch(text);
    if (fallbackMatch != null && fallbackMatch.groupCount >= 2) {
      String cleanAmount = fallbackMatch.group(2)!.replaceAll(',', '');
      return double.tryParse(cleanAmount);
    }
    
    return null;
  }
}
