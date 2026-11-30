
import 'package:equatable/equatable.dart';

class BudgetEntity extends Equatable{
  final int ? id;
  final double amount;
  final int month;
  final int year;

  BudgetEntity({
    this.id,
    required this.amount,
    required this.month,
    required this.year,
});

  @override
  List<Object?> get props => [
    id,
    amount,
    month,
    year,
  ];
}