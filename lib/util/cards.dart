import 'package:flutter/material.dart';

class ExpenseCard extends StatelessWidget {
  const ExpenseCard({
    super.key,
    required this.icon,
    required this.amount,
    required this.title,
    required this.iconColor,
    this.formattedAmount,
  });

  final String title;
  final double amount;
  final IconData icon;
  final Color iconColor;
  final String? formattedAmount;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 20,
      color: const Color.fromRGBO(43, 43, 43, 1),
      child: Padding(
        padding: const EdgeInsets.all(35.0),
        child: Column(
          children: [
            Icon(
              icon,
              size: 38,
              color: iconColor,
            ),
            const SizedBox(
              height: 10,
            ),
            Text(
              formattedAmount ?? '₦${amount.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            )
          ],
        ),
      ),
    );
  }
}
