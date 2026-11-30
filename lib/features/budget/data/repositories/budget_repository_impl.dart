
import 'package:money_tracker/features/budget/data/datasources/budget_local_data_source.dart';
import 'package:money_tracker/features/budget/domain/entities/budget_entity.dart';
import 'package:money_tracker/features/budget/domain/repositories/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository{
  final BudgetLocalDataSource localDataSource;

  BudgetRepositoryImpl({
   required this.localDataSource,
});

  @override
  Future<void> saveBudget(BudgetEntity budget) async {
    await localDataSource.saveBudget(budget);
  }

  @override
  Future<BudgetEntity?> getBudgetByMonth({
    required int month,
    required int year,
}) async {
    return await localDataSource.getBudgetByMonth(
        month: month,
        year: year);
  }
}