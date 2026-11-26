
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_data_source.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl
    implements TransactionRepository {

  final TransactionLocalDataSource localDataSource;

  TransactionRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<int> insertTransaction(
      TransactionEntity transaction,
      ) async {
    final model = TransactionModel(
      id: transaction.id,
      title: transaction.title,
      amount: transaction.amount,
      type: transaction.type,
      category: transaction.category,
      date: transaction.date,
    );

    return await localDataSource.insertTransaction(model);
  }

  @override
  Future<List<TransactionEntity>> getTransaction() async {
    return await localDataSource.getTransactions();
  }

  @override
  Future<int> updateTransaction(
      TransactionEntity transaction,
      ) async {
    final model = TransactionModel(
        id: transaction.id,
        title: transaction.title,
        amount: transaction.amount,
        type: transaction.type,
        category: transaction.category,
        date: transaction.date,);
    return await localDataSource.updateTransaction(model);
  }

  @override
  Future<int> deleteTransaction(int id) async {
    return await localDataSource.deleteTransaction(id);
  }

}