class Expense {
  Expense({
    required this.id,
    required this.amount,
    required this.description,
    required this.category,
    required this.paymentMethod,
    required this.date,
  });

  final int id;
  final double amount;
  final String description;
  final String category;
  final String paymentMethod;
  final DateTime date;
}
