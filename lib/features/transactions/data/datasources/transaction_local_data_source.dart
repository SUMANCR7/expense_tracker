

//import 'package:expense_tracker/features/transactions/data/datasources/transaction_database.dart';
//import 'package:expense_tracker/features/transactions/data/models/transaction_model.dart';
import 'package:money_tracker/features/transactions/data/datasources/transaction_database.dart';

import '../models/transaction_model.dart';

class TransactionLocalDataSource {
  final TransactionDatabase database;

  TransactionLocalDataSource ({
  required this.database,
});

  //-- Insert transaction into database
Future<int> insertTransaction(
    TransactionModel transaction,
    ) async {
  final db = await database.database;
  return await db.insert(
    'transactions',
    transaction.toMap(),
  );
}

Future<List<TransactionModel>> getTransactions() async {
  final db = await database.database;
  final result = await db.query(
    'transactions',
    orderBy: 'date DESC',
  );
  return result
      .map((map)=> TransactionModel.fromMap(map)).toList();
}

Future<int> updateTransaction(
    TransactionModel transaction,
    ) async {
  final db = await database.database;

  return await db.update('transactions', transaction.toMap(),
  where: 'id = ?',
    whereArgs: [transaction.id],
  );
}
//==== Delete
Future<int> deleteTransaction(int id) async {
  final db = await database.database;

  return await db.delete(
    'transactions',
    where: 'id = ?',
    whereArgs: [id],
  );
}

}