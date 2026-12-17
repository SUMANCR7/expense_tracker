import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_tracker/core/services/csv_export_service.dart';
import 'package:money_tracker/core/services/notification_service.dart';
import 'package:money_tracker/core/services/pdf_export_service.dart';
import 'package:money_tracker/core/services/pin_service.dart';
import 'package:money_tracker/features/app_lock/presentation/screens/pin_setup_screen.dart';
import 'package:money_tracker/features/app_lock/presentation/screens/pin_unlock_screen.dart';
import 'package:money_tracker/features/budget/presentation/screens/budget_screen.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_state.dart';
import 'package:money_tracker/features/transactions/presentation/widgets/summary_card.dart';
import 'package:money_tracker/features/transactions/presentation/widgets/transaction_list_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:money_tracker/features/app_lock/presentation/screens/app_lock_settings_screen.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _wasInBackground = false;
  bool _isShowingLock = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<TransactionBloc>().add(LoadTransactionsEvent());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _wasInBackground = true;
    }
    if (state == AppLifecycleState.resumed &&
        _wasInBackground &&
        !_isShowingLock) {
      _wasInBackground = false;
      _showPinLock();
    }
  }

  Future<void> _showPinLock() async {
    if (!mounted || _isShowingLock) return;

    //Check whether App Lock is enabled
    final isEnabled = await PinService().isAppLockEnabled();

    if(!mounted || !isEnabled) return;

    _isShowingLock = true;

    try{
      await Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => PinUnlockScreen(),)
      );
    }finally{
      _isShowingLock = false;
    }

    _isShowingLock = true;

    try {
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => PinUnlockScreen()));
    } finally {
      _isShowingLock = false;
    }
  }

  Future<void> _exportTransactions() async {
    final state = context.read<TransactionBloc>().state;

    if (state is! TransactionsLoaded) {
      return;
    }

    try {
      final filePath = await CsvExportService().exportTransactions(
        state.transactions,
      );

      await SharePlus.instance.share(
        ShareParams(
          title: 'Export Transaction',
          text: 'My Expense Tracker transactions',
          files: [XFile(filePath)],
        ),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('CSV exported successfully: $filePath')),
      );
    } catch (e, stackTrace) {
      debugPrint('EXPORT ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
  }

  Future<void> _exportPdfReport() async {
    final state = context.read<TransactionBloc>().state;

    if (state is! TransactionsLoaded) {
      return;
    }
    try {
      final filePath = await PdfExportService().exportTransactions(
        state.transactions,
      );

      if (!mounted) return;

      await SharePlus.instance.share(
        ShareParams(
          title: 'Expense Tracker PDF Report',
          text: 'My Expense Tracker Report',
          files: [XFile(filePath)],
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('PDF EXPORT ERROR: $e');
      debugPrint('PDF EXPORT STACK: $stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('PDF export failed: $e')));
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Expense Tracker'),
        centerTitle: true,

        // Open Budget Screen
        actions: [
          // CSV File
          IconButton(
            tooltip: 'Export Transaction',
            onPressed: _exportTransactions,
            icon: Icon(Icons.file_download),
          ),

          // PDF file
          IconButton(
            tooltip: 'Export PDF Report',
            onPressed: _exportPdfReport,
            icon: Icon(Icons.picture_as_pdf),
          ),

          // Monthly budget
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

          // App Lock Setup
          IconButton(
            tooltip: 'App Lock Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AppLockSettingsScreen()),
              );
            },
            icon: Icon(Icons.lock_outline),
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
