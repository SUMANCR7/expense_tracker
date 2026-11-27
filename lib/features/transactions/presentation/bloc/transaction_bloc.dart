
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_tracker/features/transactions/domain/usecases/add_transaction.dart';
import 'package:money_tracker/features/transactions/domain/usecases/calculate_transaction_summary.dart';
import 'package:money_tracker/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:money_tracker/features/transactions/domain/usecases/get_transactions.dart';
import 'package:money_tracker/features/transactions/domain/usecases/update_transaction.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState>{
  final AddTransaction addTransaction;
  final GetTransactions getTransactions;
  final UpdateTransaction updateTransaction;
  final DeleteTransaction deleteTransaction;
  final CalculateTransactionSummary calculateTransactionSummary;

  TransactionBloc({
    required this.addTransaction,
    required this.getTransactions,
    required this.updateTransaction,
    required this.deleteTransaction,
    required this.calculateTransactionSummary,
}) : super(TransactionInitial()) {
    on<AddTransactionEvent>(_onAddTransaction);
    on<LoadTransactionsEvent>(_onLoadTransactions);
    on<UpdateTransactionEvent>(_onUpdateTransaction);
    on<DeleteTransactionEvent>(_onDeleteTransaction);

  }

  //==== ADD Transaction

  Future<void> _onAddTransaction(
      AddTransactionEvent event,
      Emitter<TransactionState> emit,
      ) async {
    emit(TransactionLoading());

    try{
      //-- step-1: Save transaction
      final id = await addTransaction(event.transaction);

      // step-2: Show success
      emit(TransactionSuccess(id));

      // step-3: Load updated transactions
      final transactions = await getTransactions();

      // step-4: Calculate updated summary
      final summary = calculateTransactionSummary(transactions);

      //step-5: Emit update data
      emit(TransactionsLoaded(
          transactions: transactions,
          summary: summary));

    }catch (e){
      emit(TransactionFailure(e.toString()));
    }
  }

  //===== LOAD Transaction
  Future<void> _onLoadTransactions(
      LoadTransactionsEvent event,
      Emitter<TransactionState> emit,
      )async{
    emit(TransactionLoading());

    try{
      final transactions = await getTransactions();
      final summary = calculateTransactionSummary(transactions);
      emit(TransactionsLoaded(transactions: transactions,
      summary: summary,
      ));
    }catch(e){
      emit(TransactionFailure(e.toString()));
    }
  }

  //===== UPDATE Transaction
  Future<void>_onUpdateTransaction(
      UpdateTransactionEvent event,
      Emitter<TransactionState> emit,
      ) async {
    emit(TransactionLoading());

    try{
      print('1. Updating transaction...');
      final updatedRows = await updateTransaction(event.transaction);
      print('2. Updated rows: $updatedRows');
      if(updatedRows > 0){
        final transactions = await getTransactions();
        final summary = calculateTransactionSummary(transactions);
        emit (TransactionsLoaded(transactions:transactions,
        summary: summary,
        ));
        print('3. Update success emitted');
      }else{
        emit(TransactionFailure('Transaction update failed'));
      }
    }catch(e){
      print('Update Error: $e');
      emit(TransactionFailure(e.toString()));
    }
  }

  //====== DELETE Transaction
  Future<void> _onDeleteTransaction(
      DeleteTransactionEvent event,
      Emitter<TransactionState> emit,
      ) async {
    emit(TransactionLoading());

    try{
      final deleteRows = await deleteTransaction(event.id);

      if(deleteRows > 0){
        final transactions = await getTransactions();
        final summary = calculateTransactionSummary(transactions);
        emit(TransactionsLoaded(
            transactions : transactions,
          summary: summary,
            ));
      }else{
        emit(TransactionFailure('Transaction not found'));
      }
    }catch (e){
      emit(TransactionFailure(e.toString()));
    }
  }

  //====== CALCULATE Summary


}