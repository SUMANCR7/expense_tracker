import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_tracker/features/app_lock/presentation/screens/app_lock_gate.dart';
import 'package:money_tracker/features/budget/data/datasources/budget_local_data_source.dart';
import 'package:money_tracker/features/budget/data/repositories/budget_repository_impl.dart';
import 'package:money_tracker/features/budget/domain/usecases/get_budget_by_month.dart';
import 'package:money_tracker/features/budget/domain/usecases/save_budget.dart';
import 'package:money_tracker/features/budget/presentation/widgets/budget_notification_listener.dart';
import 'package:money_tracker/features/transactions/domain/usecases/calculate_transaction_summary.dart';
import 'package:money_tracker/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:money_tracker/features/transactions/domain/usecases/get_transactions.dart';
import 'package:money_tracker/features/transactions/domain/usecases/update_transaction.dart';
import 'package:money_tracker/features/transactions/presentation/screens/home_screen.dart';

import 'core/services/notification_service.dart';
import 'features/budget/presentation/bloc/budget_bloc.dart';
import 'features/transactions/data/datasources/transaction_database.dart';
import 'features/transactions/data/datasources/transaction_local_data_source.dart';
import 'features/transactions/data/repositories/transaction_repository_impl.dart';
import 'features/transactions/domain/usecases/add_transaction.dart';
import 'features/transactions/presentation/bloc/transaction_bloc.dart';

Future <void> main() async {
WidgetsFlutterBinding.ensureInitialized();

await NotificationService.initialize();


  // Shared Database
  final database = TransactionDatabase();

  // Transaction Data Source
  final localDataSource = TransactionLocalDataSource(
    database: database,
  );

  // Transaction Repository
  final repository = TransactionRepositoryImpl(
    localDataSource: localDataSource,
  );

  // Transaction Use Cases
  final addTransaction = AddTransaction(repository: repository,);

  final getTransactions = GetTransactions(repository: repository);

  final updateTransaction = UpdateTransaction(repository: repository,);

  final deleteTransaction = DeleteTransaction(repository: repository);

  final calculateTransactionSummary = CalculateTransactionSummary();

  //Budget Data Source
  final budgetLocalDataSource = BudgetLocalDataSource(transactionDatabase: database);

  // Budget Repository
  final budgetRepository = BudgetRepositoryImpl(localDataSource: budgetLocalDataSource);

  // Budget Use Cases
  final saveBudget = SaveBudget(budgetRepository);

  final getBudgetByMonth = GetBudgetByMonth(budgetRepository);

  //Run App
  runApp(
    MultiBlocProvider(
      providers: [
       BlocProvider(
         // Transaction Bloc
           create: (_) => TransactionBloc(
               addTransaction: addTransaction,
               getTransactions: getTransactions,
               updateTransaction: updateTransaction,
               deleteTransaction: deleteTransaction,
               calculateTransactionSummary: calculateTransactionSummary)),
        BlocProvider(
          // Budget Bloc
            create: (_) => BudgetBloc(
              saveBudget: saveBudget,
              getBudgetByMonth: getBudgetByMonth,
            ),),
      ],
      child: BudgetNotificationListener(child: MyApp()),
      ),
    );
}

// My App
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AppLockGate(),
    );
  }
}