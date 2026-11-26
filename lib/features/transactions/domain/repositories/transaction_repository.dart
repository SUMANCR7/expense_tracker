

//import 'package:expense_tracker/features/transactions/domain/entities/transaction_entity.dart';

import '../entities/transaction_entity.dart';

abstract class TransactionRepository {
  Future<int> insertTransaction(TransactionEntity transaction,);

  Future<List<TransactionEntity>> getTransaction();
  Future<int> updateTransaction(TransactionEntity transaction);
  Future<int> deleteTransaction(int id);
}