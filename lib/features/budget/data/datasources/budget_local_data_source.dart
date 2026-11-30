
import 'package:money_tracker/features/budget/domain/entities/budget_entity.dart';
import 'package:money_tracker/features/transactions/data/datasources/transaction_database.dart';
import 'package:sqflite/sqflite.dart';

class BudgetLocalDataSource {
  final TransactionDatabase transactionDatabase;

  BudgetLocalDataSource({
    required this.transactionDatabase,
});

  //save or update monthly budget
Future<void> saveBudget (BudgetEntity budget) async {
  final db = await transactionDatabase.database;
  
  await db.insert(
      'budgets',
    {
      'amount': budget.amount,
      'month' : budget.month,
      'year' : budget.year,
    },
    conflictAlgorithm: ConflictAlgorithm.replace,
      );
}
// Get budget for a specific month
Future<BudgetEntity?> getBudgetByMonth({
    required int month,
  required int year,
}) async {
  final db = await transactionDatabase.database;

  final result = await db.query(
    'budgets',
    where: 'month = ? AND year = ?',
    whereArgs: [month, year],
  );
  if(result.isEmpty){
    return null;
  }
  final budgetData = result.first;

  return BudgetEntity(
    id: budgetData['id'] as int,
      amount: (budgetData['amount'] as num).toDouble(),
      month: budgetData['month'] as int,
      year: budgetData['year'] as int,);
}
}