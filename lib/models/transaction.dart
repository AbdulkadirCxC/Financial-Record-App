class FinanceTransaction {
  final int? id;
  final String sender;
  final double amount;
  final String type; // 'income' or 'expense'
  final DateTime date;
  final String body; // full SMS body for reference

  FinanceTransaction({
    this.id,
    required this.sender,
    required this.amount,
    required this.type,
    required this.date,
    required this.body,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender': sender,
      'amount': amount,
      'type': type,
      'date': date.toIso8601String(),
      'body': body,
    };
  }

  factory FinanceTransaction.fromMap(Map<String, dynamic> map) {
    return FinanceTransaction(
      id: map['id'],
      sender: map['sender'],
      amount: map['amount'],
      type: map['type'],
      date: DateTime.parse(map['date']),
      body: map['body'],
    );
  }
}
