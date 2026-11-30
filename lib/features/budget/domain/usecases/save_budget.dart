
import 'package:money_tracker/features/budget/domain/entities/budget_entity.dart';
import 'package:money_tracker/features/budget/domain/repositories/budget_repository.dart';

class SaveBudget {
  final BudgetRepository repository;

  SaveBudget(this.repository);

  Future<void> call(BudgetEntity budget) async {
    await repository.saveBudget(budget);
  }
}