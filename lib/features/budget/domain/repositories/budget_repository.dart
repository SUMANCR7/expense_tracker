
import 'package:money_tracker/features/budget/domain/entities/budget_entity.dart';

abstract class BudgetRepository {
  Future<void> saveBudget(BudgetEntity budget);

  Future<BudgetEntity?> getBudgetByMonth({
    required int month,
    required int year,
});
}