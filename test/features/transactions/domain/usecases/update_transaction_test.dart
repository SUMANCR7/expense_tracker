
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:money_tracker/features/transactions/domain/usecases/update_transaction.dart';

class FakeTransactionRepository implements TransactionRepository{
  TransactionEntity ? updatedTransaction;

  @override
  Future<int> updateTransaction(TransactionEntity transaction)async{
    updatedTransaction = transaction;
    return 1;
  }
  @override
  Future<int> insertTransaction(TransactionEntity transaction)async{
    throw UnimplementedError();
  }

  @override
  Future<List<TransactionEntity>> getTransaction()async{
    throw UnimplementedError();
  }

  @override
  Future<int> deleteTransaction(int id)async{
    throw UnimplementedError();
  }
}

void main(){
  late FakeTransactionRepository fakeRepository;
  late UpdateTransaction updateTransaction;

  setUp((){
    fakeRepository = FakeTransactionRepository();

    updateTransaction = UpdateTransaction(
        repository: fakeRepository);
  });

  test('Should update transaction and return affected rows', ()async{

    // Arrange
    final transaction = TransactionEntity(
        id: 101,
        title: 'Update Salary',
        amount: 35000,
        type: TransactionType.income,
        category: 'Salary',
        date: DateTime(2026, 12, 1));

    // Act
    final result = await updateTransaction(transaction);

    // Assert
    expect(result, 1);
    expect(fakeRepository.updatedTransaction, transaction);
  });
}













