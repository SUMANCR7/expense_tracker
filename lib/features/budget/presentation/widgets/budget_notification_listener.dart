import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:money_tracker/features/budget/presentation/bloc/budget_event.dart';
import 'package:money_tracker/features/budget/presentation/bloc/budget_state.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/notification_service.dart';
import '../bloc/budget_bloc.dart';

class BudgetNotificationListener extends StatefulWidget {
  final Widget child;

  const BudgetNotificationListener({super.key,
  required this.child,
  });

  @override
  State<BudgetNotificationListener> createState() =>
      _BudgetNotificationListenerState();
}

class _BudgetNotificationListenerState extends State<BudgetNotificationListener> {
  double? _budgetAmount;
  //double? _lastBudgetAmount;

  List<TransactionEntity> _transactions = [];

  bool _sent80Percent = false;
  bool _sentExceeded = false;

  bool _isInitialized = false;

  late SharedPreferences _preferences;

  String get _currentMonthKey{
    final now = DateTime.now();
    return '${now.year}_${now.month}';
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    _preferences = await SharedPreferences.getInstance();






    _sent80Percent =
        _preferences.getBool('${_currentMonthKey}_80') ?? false;
    _sentExceeded =
        _preferences.getBool('${_currentMonthKey}_100') ?? false;

    print('Saved 80 status: $_sent80Percent');
    print('Saved 100 status: $_sentExceeded');

    _isInitialized = true;

    if(!mounted) return;

    final now = DateTime.now();

    context.read<BudgetBloc>().add(
      GetBudgetEvent(
          month: now.month,
          year: now.year)
    );
  }

 Future <void> _checkBudget() async {

    if(!_isInitialized) return ;

    final budget = _budgetAmount;

    if(budget == null || budget <= 0){
      return;
    }
    final now = DateTime.now();

    final monthlyExpense = _transactions
    .where((transaction){
      return transaction.type == TransactionType.expense &&
      transaction.date.month == now.month &&
      transaction.date.year == now.year;
    }).fold<double>(
      0,
        (sum,transaction) => sum + transaction.amount,
    );

    // DEBUG PRINTS
    print('Budget: $budget');
    print('Monthly Expense: $monthlyExpense');
    print('80% Sent: $_sent80Percent');
    print('Initialized: $_isInitialized');


// Notification condition
    if(monthlyExpense > budget && !_sentExceeded){
      _sentExceeded = true;
      _sent80Percent = true;

      await _preferences.setBool('${_currentMonthKey}_80', true);
      await _preferences.setBool('${_currentMonthKey}_100', true);


       await NotificationService.showNotification(
            id: 100,
            title: 'Budget Exceeded!',
            body: 'You have exceeded your monthly budget.',);

    }else if (monthlyExpense >= budget * 0.8 &&
    !_sent80Percent ){
      _sent80Percent = true;

      await _preferences.setBool('${_currentMonthKey}_80', true);

      print('80% CONDITION MATCHED!');

     await   NotificationService.showNotification(
            id: 80,
            title: 'Budget Warning',
            body: 'You have used 80% of your monthly budget.');

      print('80% NOTIFICATION CALLED!');

    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
        listeners: [
          BlocListener<BudgetBloc, BudgetState>(
              listener: (context, state){
                if(state is BudgetLoaded){
                  final newAmount = state.budget?.amount;

                  // if(newAmount != _lastBudgetAmount){
                  //   _sent80Percent = false;
                  //   _sentExceeded = false;
                  //   _lastBudgetAmount = newAmount;
                  // }

                  _budgetAmount = newAmount;
                unawaited(_checkBudget()) ;
                }
              },
              ),
          BlocListener<TransactionBloc, TransactionState>(
              listener: (context, state){
                if(state is TransactionsLoaded){
                  _transactions = state.transactions;
                  unawaited(_checkBudget()) ;
                }
              })
        ],
        child: widget.child,);
  }
}
