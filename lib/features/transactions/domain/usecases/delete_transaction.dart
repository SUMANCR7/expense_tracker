
import 'package:money_tracker/features/transactions/domain/repositories/transaction_repository.dart';

class DeleteTransaction {
  final TransactionRepository repository;

  DeleteTransaction({
    required this.repository,
});

  Future<int> call(int id) async {
    return await repository.deleteTransaction(id);
  }
}