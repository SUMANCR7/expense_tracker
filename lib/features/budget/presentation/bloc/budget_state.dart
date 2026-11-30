
import 'package:equatable/equatable.dart';
import 'package:money_tracker/features/budget/domain/entities/budget_entity.dart';

abstract class BudgetState extends Equatable{
  BudgetState();

  @override
  List<Object?> get props => [];
}

class BudgetInitial extends BudgetState{}

class BudgetLoading extends BudgetState{}

class BudgetLoaded extends BudgetState{
  final BudgetEntity? budget;

  BudgetLoaded(this.budget);

  @override
  List<Object?> get props => [budget];
}

class BudgetError extends BudgetState{
  final String message;

  BudgetError(this.message);

  @override
  List<Object?> get props => [message];
}

