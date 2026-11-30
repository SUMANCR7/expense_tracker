
import 'package:money_tracker/features/budget/domain/entities/budget_entity.dart';
import 'package:money_tracker/features/budget/domain/repositories/budget_repository.dart';

class GetBudgetByMonth {
  final BudgetRepository repository;

  GetBudgetByMonth(this.repository);

  Future<BudgetEntity?> call({
    required int month,
    required int year,
}) async {
    return await repository.getBudgetByMonth(
        month: month,
        year: year);
  }

}