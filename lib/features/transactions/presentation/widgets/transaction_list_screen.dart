import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';

import 'package:money_tracker/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_state.dart';
import 'package:money_tracker/features/transactions/presentation/screens/edit_transaction_screen.dart';
import 'package:money_tracker/features/transactions/presentation/screens/transaction_details_screen.dart';

class TransactionList extends StatefulWidget {
  const TransactionList({super.key});

  @override
  State<TransactionList> createState() => _TransactionListState();
}

class _TransactionListState extends State<TransactionList> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, state) {
        if (state is TransactionLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is TransactionsLoaded) {
          if (state.transactions.isEmpty) {
            return const Center(child: Text('No transactions found'));
          }

          return ListView.builder(
            itemCount: state.transactions.length,
            itemBuilder: (context, index) {
              final transaction = state.transactions[index];

              final isIncome = transaction.type == TransactionType.income;
              final formattedAmount = NumberFormat('#,##0.00').format(transaction.amount);
              final transactionIcon = isIncome
              ? Icons.arrow_downward : Icons.arrow_upward;

              return ListTile(
                onTap: (){
                  Navigator.push(
                      context, MaterialPageRoute(
                      builder: (_)=> TransactionDetailsScreen(transaction: transaction,)));
                },
                leading: Icon(
                  transactionIcon,
                  color: isIncome ? Colors.green : Colors.red,
                ),
                title: Text(transaction.title),
                subtitle: Text('${transaction.category} • ${transaction.date.day}/${transaction.date.month}/${transaction.date.year}'),

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                   // Text('${transaction.amount}'),
                    Text( '${ transaction.type == TransactionType.income
                    ? '+' : '-'} $formattedAmount', style: TextStyle(
                      color: transaction.type == TransactionType.income
                          ? Colors.green : Colors.red, fontWeight: .bold
                    ),
                    ),

                    IconButton(
                      onPressed: () async {
                        await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EditTransactionScreen(transaction: transaction),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit),
                    ),
                    SizedBox(width: 5),
                    IconButton(
                      onPressed: () async {
                        final shouldDelete = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) {
                            return AlertDialog(
                              title: Text('Delete Transaction?'),
                              content: Text(
                                'Are you sure you want to delete this transactions?',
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
                                  child: Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                        if(shouldDelete == true && context.mounted){
                          context.read<TransactionBloc>().add(
                            DeleteTransactionEvent(transaction.id!),
                          );
                        }
                      },
                      icon: Icon(Icons.delete, color: Colors.red),
                    ),
                  ],
                ),
              );
            },
          );
        }

        if (state is TransactionFailure) {
          return Center(child: Text(state.message));
        }

        return const SizedBox.shrink();
      },
    );
  }
}
