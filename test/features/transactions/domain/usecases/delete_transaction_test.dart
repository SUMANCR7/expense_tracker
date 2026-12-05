

import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:money_tracker/features/transactions/domain/usecases/delete_transaction.dart';

class FakeTransactionRepository implements TransactionRepository{
  int ? deletedId;

  @override
  Future<int> deleteTransaction(int id)async{
    deletedId = id;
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
  Future<int> updateTransaction(TransactionEntity transaction)async{
    throw UnimplementedError();
  }
}

void main(){
  late FakeTransactionRepository fakeRepository;
  late DeleteTransaction deleteTransaction;
  
  setUp((){
    fakeRepository = FakeTransactionRepository();
    
    deleteTransaction = DeleteTransaction(repository: fakeRepository);
  });

  test('Should delete transaction and return affected rows', ()async{
    // Arrange
    const transactionId = 101;

    // Act
    final result = await deleteTransaction(transactionId);

    // Assert
    expect(result, 1);
    expect(fakeRepository.deletedId, transactionId);
  });

}















