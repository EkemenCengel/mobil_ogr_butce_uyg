class Transaction {
  final int? id;
  final int? userId;
  final String type; // 'income' or 'expense'
  final String category;
  final double amount;
  final String description;
  final String date;

  Transaction({
    this.id,
    this.userId,
    required this.type,
    required this.category,
    required this.amount,
    this.description = '',
    required this.date,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.tryParse(json['user_id']?.toString() ?? ''),
      type: json['type'] ?? 'expense',
      category: json['category'] ?? '',
      amount: json['amount'] is double ? json['amount'] : double.tryParse(json['amount'].toString()) ?? 0.0,
      description: json['description'] ?? '',
      date: json['date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'category': category,
    'amount': amount,
    'description': description,
    'date': date,
  };

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';
}
