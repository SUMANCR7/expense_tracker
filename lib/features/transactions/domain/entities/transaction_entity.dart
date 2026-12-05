
import 'package:equatable/equatable.dart';

enum TransactionType{
  income,
  expense,
}

class TransactionEntity extends Equatable{
  final int? id;
  final String title;
  final double amount;
  final TransactionType type;
  final String category;
  final DateTime date;

  const TransactionEntity({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
});

  @override
  List<Object?> get props =>[
    id,
    title,
    amount,
    type,
    category,
    date,
  ];

}


// final transaction = TransactionEntity(
//   title: 'Monthly Salary',
//   amount: 30000,
//   type: TransactionType.income,
//   category: 'Salary',
//   date: DateTime.now(),
// );
//
// final transaction_1 = TransactionEntity(
//     title: 'Lunch',
//     amount: 250,
//     type: TransactionType.expense,
//     category: 'Food',
//     date: DateTime.now(),
// );

