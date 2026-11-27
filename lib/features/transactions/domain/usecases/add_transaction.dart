
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/domain/repositories/transaction_repository.dart';

class AddTransaction {
  final TransactionRepository repository;

  AddTransaction({
   required this.repository,
});

  Future<int> call (TransactionEntity transaction) async {
    return await repository.insertTransaction(transaction);
  }

}