
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_tracker/features/budget/domain/usecases/get_budget_by_month.dart';
import 'package:money_tracker/features/budget/domain/usecases/save_budget.dart';
import 'package:money_tracker/features/budget/presentation/bloc/budget_event.dart';
import 'package:money_tracker/features/budget/presentation/bloc/budget_state.dart';

class BudgetBloc extends Bloc<BudgetEvent, BudgetState>{
  final SaveBudget saveBudget;
  final GetBudgetByMonth getBudgetByMonth;

BudgetBloc({
    required this.saveBudget,
  required this.getBudgetByMonth,
}) : super(BudgetInitial()){
  // Save Budget
  on<SaveBudgetEvent>((event, emit) async {
    emit(BudgetLoading());
    try{
      await saveBudget(event.budget);
      emit(BudgetLoaded(event.budget));
    }catch(e){
      emit(BudgetError(e.toString()));
    }
  });

  // Get Budget
  on<GetBudgetEvent>((event, emit) async {
    emit(BudgetLoading());

    try{
      final budget = await getBudgetByMonth(
        month: event.month,
        year: event.year,
      );
    emit(BudgetLoaded(budget));
    }catch (e){
      emit (BudgetError(e.toString()));
    }
  });
}
}