
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_tracker/features/transactions/domain/usecases/add_transaction.dart';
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

  TransactionBloc({
    required this.addTransaction,
    required this.getTransactions,
    required this.updateTransaction,
    required this.deleteTransaction,
}) : super(TransactionInitial()) {
    on<AddTransactionEvent>(_onAddTransaction);
    on<LoadTransactionsEvent>(_onLoadTransactions);
    on<UpdateTransactionEvent>(_onUpdateTransaction);
    on<DeleteTransactionEvent>(_onDeleteTransaction);
  }

  Future<void> _onAddTransaction(
      AddTransactionEvent event,
      Emitter<TransactionState> emit,
      ) async {
    emit(TransactionLoading());
    try{
      final id = await addTransaction(event.transaction);
      emit(TransactionSuccess(id));
    }catch (e){
      emit(TransactionFailure(e.toString()));
    }
  }

  Future<void> _onLoadTransactions(
      LoadTransactionsEvent event,
      Emitter<TransactionState> emit,
      )async{
    emit(TransactionLoading());

    try{
      final transactions = await getTransactions();
      emit(TransactionsLoaded(transactions));
    }catch(e){
      emit(TransactionFailure(e.toString()));
    }
  }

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
        emit (TransactionsLoaded(transactions));
        print('3. Update success emitted');
      }else{
        emit(TransactionFailure('Transaction update failed'));
      }
    }catch(e){
      print('Update Error: $e');
      emit(TransactionFailure(e.toString()));
    }
  }

  Future<void> _onDeleteTransaction(
      DeleteTransactionEvent event,
      Emitter<TransactionState> emit,
      ) async {
    emit(TransactionLoading());

    try{
      final deleteRows = await deleteTransaction(event.id);

      if(deleteRows > 0){
        final transactions = await getTransactions();
        emit (TransactionsLoaded(transactions));
      }else{
        emit(TransactionFailure('Transaction not found'));
      }
    }catch (e){
      emit(TransactionFailure(e.toString()));
    }
  }

}