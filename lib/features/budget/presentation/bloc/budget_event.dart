
import 'package:equatable/equatable.dart';
import 'package:money_tracker/features/budget/domain/entities/budget_entity.dart';

abstract class BudgetEvent extends Equatable{
  BudgetEvent();

  @override
  List<Object?> get props => [];
}

// save Budget Event
class SaveBudgetEvent extends BudgetEvent{
  final BudgetEntity budget;

  SaveBudgetEvent(this.budget);
  @override
  List<Object?> get props => [budget];
}

// Get Budget Event
class GetBudgetEvent extends BudgetEvent{
  final int month;
  final int year;

  GetBudgetEvent({
    required this.month,
    required this.year,
});

  @override
  List<Object?> get props => [month, year];
}