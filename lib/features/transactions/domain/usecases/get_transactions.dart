

import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/domain/repositories/transaction_repository.dart';

class GetTransactions {
  final TransactionRepository repository;

  GetTransactions({
    required this.repository,
});

  Future<List<TransactionEntity>> call() async {
    return await repository.getTransaction();
  }

}