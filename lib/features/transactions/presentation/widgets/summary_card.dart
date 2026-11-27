import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;

  const SummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            SizedBox(height: 8,),
            Text('৳ ${amount.toStringAsFixed(2)}',
            style: TextStyle(fontSize: 20,
            fontWeight: .bold,
              color: color,
            ),
            )
          ],
        ),
      ),
    );
  }
}
