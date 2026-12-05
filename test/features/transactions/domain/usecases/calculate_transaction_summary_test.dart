

import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/domain/usecases/calculate_transaction_summary.dart';

void main(){
  final useCase = CalculateTransactionSummary();

  // For zero balance
  test('Should return zero when transaction list is empty',(){
    // Arrange
    final transactions = <TransactionEntity>[];

    // Act
    final result = useCase(transactions);

    // Assert
    expect(result.totalIncome, 0);
    expect(result.totalExpense, 0);
    expect(result.totalBalance, 0);
  });

// For get income
  test('Should calculate income correctly', (){
    // Arrange
    final transactions = [
      TransactionEntity(
          title: 'Salary',
          amount: 5000,
          type: TransactionType.income,
          category: 'Salary',
          date: DateTime(2026, 12, 1)),
    ];

    //Act
    final result = useCase(transactions);

    //Assert
    expect(result.totalIncome, 5000);
    expect(result.totalExpense, 0);
    expect(result.totalBalance, 5000);
  });

  // ### for expense
  test('Should calculate expense correctly', (){

    //Arrange
    final transactions = [
      TransactionEntity(
          title: 'Lunch',
          amount: 2000,
          type: TransactionType.expense,
          category: 'Food',
          date: DateTime(2026, 12, 1),)
    ];
    // Act
    final result = useCase(transactions);

    //Assert
    expect(result.totalIncome, 0);
    expect(result.totalExpense, 2000);
    expect(result.totalBalance, -2000);
  });

  // ### for income, expense and balance
  test('Should calculate income, expense and balance correctly', (){

    //Arrange
    final transactions = [
      // Income
      TransactionEntity(
          title: 'Salary',
          amount: 5000,
          type: TransactionType.income,
          category: 'Salary',
          date: DateTime(2026, 12, 1),),

      // Expense
      TransactionEntity(
          title: 'Lunch',
          amount: 2000,
          type: TransactionType.expense,
          category: 'Food',
          date: DateTime(2026, 12, 2))
    ];

    // Act
    final result = useCase(transactions);

    //Assert
    expect(result.totalIncome, 5000);
    expect(result.totalExpense, 2000);
    expect(result.totalBalance, 3000);
  });
}



























