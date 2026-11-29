
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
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
  DateTime? selectedMonth;
  String searchQuery = '';
  TransactionType? selectedType;
  String selectedSort = 'newest';

  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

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

          // Month Filter
          final filteredTransactions = selectedMonth == null
              ? state.transactions
              : state.transactions.where((transaction) {
            return transaction.date.year == selectedMonth!.year &&
                transaction.date.month == selectedMonth!.month;
          }).toList();

          // Monthly Summary
          final monthlyIncome = filteredTransactions
              .where(
                (transaction) =>
            transaction.type == TransactionType.income,
          )
              .fold<double>(
            0,
                (sum, transaction) => sum + transaction.amount,
          );

          final monthlyExpense = filteredTransactions
              .where(
                (transaction) =>
            transaction.type == TransactionType.expense,
          )
              .fold<double>(
            0,
                (sum, transaction) => sum + transaction.amount,
          );

          final monthlyBalance = monthlyIncome - monthlyExpense;

          // Group Expenses by Category
          final Map<String, double> categoryExpenses = {};

          for (final transaction in filteredTransactions) {
            if (transaction.type == TransactionType.expense) {
              categoryExpenses.update(
                transaction.category,
                    (existingAmount) =>
                existingAmount + transaction.amount,
                ifAbsent: () => transaction.amount,
              );
            }
          }

          // Search and Type Filter
          final displayedTransactions = filteredTransactions.where(
                (transaction) {
              final query = searchQuery.toLowerCase().trim();

              final matchesSearch =
                  transaction.title.toLowerCase().contains(query) ||
                      transaction.category.toLowerCase().contains(query);

              final matchesType = selectedType == null ||
                  transaction.type == selectedType;

              return matchesSearch && matchesType;
            },
          ).toList();

          // Sorting
          if (selectedSort == 'newest') {
            displayedTransactions.sort(
                  (a, b) => b.date.compareTo(a.date),
            );
          } else if (selectedSort == 'oldest') {
            displayedTransactions.sort(
                  (a, b) => a.date.compareTo(b.date),
            );
          } else if (selectedSort == 'highest') {
            displayedTransactions.sort(
                  (a, b) => b.amount.compareTo(a.amount),
            );
          } else if (selectedSort == 'lowest') {
            displayedTransactions.sort(
                  (a, b) => a.amount.compareTo(b.amount),
            );
          }

          final categoryColors = [
            Colors.blue,
            Colors.orange,
            Colors.green,
            Colors.purple,
            Colors.red,
            Colors.teal,
            Colors.pink,
          ];

          return ListView(
            children: [
              // Month Picker
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedMonth == null
                            ? 'All Transactions'
                            : '${selectedMonth!.month}/${selectedMonth!.year}',
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: selectedMonth ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2040),
                        );

                        if (pickedDate != null) {
                          setState(() {
                            selectedMonth = DateTime(
                              pickedDate.year,
                              pickedDate.month,
                            );
                          });
                        }
                      },
                      child: const Text('Select Month'),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          selectedMonth = null;
                        });
                      },
                      child: const Text('All'),
                    ),
                  ],
                ),
              ),

              // Search Box
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search by title or category',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                      onPressed: () {
                        setState(() {
                          searchController.clear();
                          searchQuery = '';
                        });
                      },
                      icon: const Icon(Icons.clear),
                    )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              // Income / Expense Filter
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: selectedType == null,
                        onSelected: (_) {
                          setState(() {
                            selectedType = null;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Income'),
                        selected:
                        selectedType == TransactionType.income,
                        onSelected: (_) {
                          setState(() {
                            selectedType = TransactionType.income;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Expense'),
                        selected:
                        selectedType == TransactionType.expense,
                        onSelected: (_) {
                          setState(() {
                            selectedType = TransactionType.expense;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Sorting Dropdown
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const Text(
                      'Sort by:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButton<String>(
                        value: selectedSort,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(
                            value: 'newest',
                            child: Text('Newest First'),
                          ),
                          DropdownMenuItem(
                            value: 'oldest',
                            child: Text('Oldest First'),
                          ),
                          DropdownMenuItem(
                            value: 'highest',
                            child: Text('Highest Amount'),
                          ),
                          DropdownMenuItem(
                            value: 'lowest',
                            child: Text('Lowest Amount'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedSort = value;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Monthly Summary Cards
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              const Text('Income'),
                              Text(
                                NumberFormat('#,##0.00')
                                    .format(monthlyIncome),
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              const Text('Expense'),
                              Text(
                                NumberFormat('#,##0.00')
                                    .format(monthlyExpense),
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              const Text('Balance'),
                              Text(
                                NumberFormat('#,##0.00')
                                    .format(monthlyBalance),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Expense Pie Chart
              if (categoryExpenses.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Expense by Category',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sections: categoryExpenses.entries
                          .toList()
                          .asMap()
                          .entries
                          .map((item) {
                        final entry = item.value;

                        return PieChartSectionData(
                          value: entry.value,
                          title: entry.key,
                          color: categoryColors[
                          item.key % categoryColors.length],
                          radius: 80,
                          titleStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                // Category Legend
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: categoryExpenses.entries
                        .toList()
                        .asMap()
                        .entries
                        .map((item) {
                      final entry = item.value;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: categoryColors[
                                item.key % categoryColors.length],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(entry.key)),
                            Text(
                              NumberFormat('#,##0.00')
                                  .format(entry.value),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],

              // Empty Search Result
              if (displayedTransactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text('No matching transactions found'),
                  ),
                ),

              // Transaction List
              ...displayedTransactions.map((transaction) {
                final isIncome =
                    transaction.type == TransactionType.income;

                final formattedAmount = NumberFormat('#,##0.00')
                    .format(transaction.amount);

                final transactionIcon = isIncome
                    ? Icons.arrow_downward
                    : Icons.arrow_upward;

                return ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TransactionDetailsScreen(
                          transaction: transaction,
                        ),
                      ),
                    );
                  },
                  leading: Icon(
                    transactionIcon,
                    color: isIncome ? Colors.green : Colors.red,
                  ),
                  title: Text(transaction.title),
                  subtitle: Text(
                    '${transaction.category} • '
                        '${transaction.date.day}/'
                        '${transaction.date.month}/'
                        '${transaction.date.year}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${isIncome ? '+' : '-'} $formattedAmount',
                        style: TextStyle(
                          color: isIncome ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      // Edit Button
                      IconButton(
                        onPressed: () async {
                          await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditTransactionScreen(
                                transaction: transaction,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit),
                      ),

                      const SizedBox(width: 5),

                      // Delete Button
                      IconButton(
                        onPressed: () async {
                          final shouldDelete =
                          await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) {
                              return AlertDialog(
                                title: const Text(
                                  'Delete Transaction?',
                                ),
                                content: const Text(
                                  'Are you sure you want to delete this transaction?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(
                                        dialogContext,
                                        false,
                                      );
                                    },
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(
                                        dialogContext,
                                        true,
                                      );
                                    },
                                    child: const Text(
                                      'Delete',
                                      style: TextStyle(
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );

                          if (shouldDelete == true &&
                              context.mounted) {
                            context.read<TransactionBloc>().add(
                              DeleteTransactionEvent(
                                transaction.id!,
                              ),
                            );
                          }
                        },
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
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
