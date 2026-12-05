import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:money_tracker/features/transactions/domain/usecases/add_transaction.dart';

// Fake Repository
class FakeTransactionRepository implements TransactionRepository{
  TransactionEntity ? insertedTransaction;

  @override
  Future<int> insertTransaction (TransactionEntity transaction) async{
    insertedTransaction = transaction;
    return 101;
  }

  @override
  Future<List<TransactionEntity>> getTransaction()async{
  throw UnimplementedError();
  }

  @override
  Future<int> updateTransaction(TransactionEntity transaction)async{
    throw UnimplementedError();
  }

  @override
  Future<int> deleteTransaction (int id) async{
    throw UnimplementedError();
  }
}

void main(){
  late FakeTransactionRepository fakeRepository;
  late AddTransaction addTransaction;

  setUp((){
    fakeRepository = FakeTransactionRepository();

    addTransaction = AddTransaction(
        repository: fakeRepository,);
  });

  test('Should insert transaction and return its ID',()async{

   // Arrange
    final transaction = TransactionEntity(
        title: 'Monthly Salary',
        amount: 30000,
        type: TransactionType.income,
        category: 'Salary',
        date: DateTime(2026, 12, 1));

    //Act
    final result = await addTransaction(transaction);

    // Assert
    expect(result, 101);
    expect(fakeRepository.insertedTransaction, transaction);
  });
}













