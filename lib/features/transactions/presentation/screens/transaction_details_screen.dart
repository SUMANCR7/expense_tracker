import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:money_tracker/features/transactions/presentation/screens/edit_transaction_screen.dart';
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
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

            SizedBox(height: 24),

            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EditTransactionScreen(transaction: transaction),
                      ),
                    );

                    if (result == true && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  icon: Icon(Icons.edit),

                  label: Text('Edit'),
                ),
                SizedBox(width: 12),

                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final shouldDelete = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) {
                        return AlertDialog(
                          title: Text('Delete Transaction?'),
                          content: Text(
                            'Are you sure want to delete this transaction?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(dialogContext, false);
                              },
                              child: Text('Cancel'),
                            ),

                            TextButton(
                              onPressed: () {
                                Navigator.pop(dialogContext, true);
                              },
                              child: Text('Delete'),
                            ),
                          ],
                        );
                      },
                    );
                    if (shouldDelete == true && context.mounted) {
                      context.read<TransactionBloc>().add(
                        DeleteTransactionEvent(transaction.id!),
                      );
                      Navigator.pop(context);
                    }
                  },
                  icon: Icon(Icons.delete),
                  label: Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
