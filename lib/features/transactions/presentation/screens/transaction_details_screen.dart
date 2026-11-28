import 'package:flutter/material.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:path/path.dart';

class TransactionDetailsScreen extends StatelessWidget {
  final TransactionEntity transaction;

  const TransactionDetailsScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;

    final amountColor = isIncome ? Colors.green : Colors.red;

    final sign = isIncome ? '+' : '-';

    return Scaffold(
      appBar: AppBar(title: Text('Transaction Details')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              '$sign${transaction.amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 28,
                fontWeight: .bold,
                color: amountColor,
              ),
            ),
          ),
          SizedBox(height: 24),

          Text('Title: ${transaction.title}'),
          SizedBox(height: 12),
          Text('Type: ${transaction.type.name}'),
          SizedBox(height: 12),
          Text('Category: ${transaction.category}'),
          SizedBox(height: 12),

          Text(
            'Date : ${transaction.date.day}/'
            '${transaction.date.month}/'
            '${transaction.date.year}',
          ),
        ],
      ),
    );
  }
}
