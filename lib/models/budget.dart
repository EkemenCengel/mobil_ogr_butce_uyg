class Budget {
  final int? id;
  final int month;
  final int year;
  final double totalLimit;
  final double? totalExpense;
  final double? percentage;
  final String? warning;

  Budget({
    this.id,
    required this.month,
    required this.year,
    required this.totalLimit,
    this.totalExpense,
    this.percentage,
    this.warning,
  });

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? ''),
      month: json['month'] is int ? json['month'] : int.parse(json['month'].toString()),
      year: json['year'] is int ? json['year'] : int.parse(json['year'].toString()),
      totalLimit: json['total_limit'] is double
          ? json['total_limit']
          : double.tryParse(json['total_limit']?.toString() ?? '0') ?? 0.0,
      totalExpense: json['total_expense'] is double
          ? json['total_expense']
          : double.tryParse(json['total_expense']?.toString() ?? '0'),
      percentage: json['percentage'] is double
          ? json['percentage']
          : double.tryParse(json['percentage']?.toString() ?? '0'),
      warning: json['warning'],
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'year': year,
    'total_limit': totalLimit,
  };
}
