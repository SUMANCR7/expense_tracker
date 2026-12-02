import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_tracker/core/services/notification_service.dart';
import 'package:money_tracker/features/budget/presentation/screens/budget_screen.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_state.dart';
import 'package:money_tracker/features/transactions/presentation/widgets/summary_card.dart';
import 'package:money_tracker/features/transactions/presentation/widgets/transaction_list_screen.dart';

import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    context.read<TransactionBloc>().add(LoadTransactionsEvent());
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Expense Tracker'),
        centerTitle: true,

        // Open Budget Screen
        actions: [
          IconButton(
            tooltip: 'Monthly Budget',
            icon: Icon(Icons.account_balance_wallet),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BudgetScreen()),
              );
            },
          ),
          // Test Notification
          IconButton(
            tooltip: 'Test Notification',
            icon: Icon(Icons.notifications),

            onPressed: () {
              NotificationService.showNotification(
                id: 1,
                title: 'Test Notification',
                body: 'Your notification system is working!',
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Section
            BlocBuilder<TransactionBloc, TransactionState>(
              builder: (context, state) {
                if (state is TransactionsLoaded) {
                  final summary = state.summary;

                  return Column(
                    children: [
                      // Total Balance
                      SizedBox(
                        width: double.infinity,
                        child: SummaryCard(
                          title: 'Total Balance',
                          amount: summary.totalBalance,
                          color: Colors.blue,
                        ),
                      ),

                      // Income and Expense
                      Row(
                        children: [
                          Expanded(
                            child: SummaryCard(
                              title: 'Total Income',
                              amount: summary.totalIncome,
                              color: Colors.green,
                            ),
                          ),
                          Expanded(
                            child: SummaryCard(
                              title: 'Total Expense',
                              amount: summary.totalExpense,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }
                if (state is TransactionLoading) {
                  return Center(child: const CircularProgressIndicator());
                }
                if (state is TransactionFailure) {
                  return Text(state.message);
                }
                return const SizedBox.shrink();
              },
            ),
            SizedBox(height: 16),

            Text(
              'Recent Transactions',
              style: TextStyle(fontSize: 20, fontWeight: .bold),
            ),

            const SizedBox(height: 16),

            Expanded(child: TransactionList()),
          ],
        ),
      ),
    );
  }
}
