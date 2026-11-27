import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_tracker/features/transactions/domain/usecases/calculate_transaction_summary.dart';
import 'package:money_tracker/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:money_tracker/features/transactions/domain/usecases/get_transactions.dart';
import 'package:money_tracker/features/transactions/domain/usecases/update_transaction.dart';
import 'package:money_tracker/features/transactions/presentation/screens/home_screen.dart';

import 'features/transactions/data/datasources/transaction_database.dart';
import 'features/transactions/data/datasources/transaction_local_data_source.dart';
import 'features/transactions/data/repositories/transaction_repository_impl.dart';
import 'features/transactions/domain/usecases/add_transaction.dart';
import 'features/transactions/presentation/bloc/transaction_bloc.dart';

void main() {
  final database = TransactionDatabase();

  final localDataSource = TransactionLocalDataSource(
    database: database,
  );

  final repository = TransactionRepositoryImpl(
    localDataSource: localDataSource,
  );

  final addTransaction = AddTransaction(
    repository: repository,
  );

  final getTransactions = GetTransactions(repository: repository);

  final updateTransaction = UpdateTransaction(repository: repository,);

  final calculateTransactionSummary = CalculateTransactionSummary();

  runApp(
    BlocProvider(
      create: (_) => TransactionBloc(
        addTransaction: addTransaction, 
        getTransactions: getTransactions,
        updateTransaction: updateTransaction,
        deleteTransaction: DeleteTransaction(repository: repository),
        calculateTransactionSummary: calculateTransactionSummary,
      ),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: HomeScreen(),

    );
  }
}