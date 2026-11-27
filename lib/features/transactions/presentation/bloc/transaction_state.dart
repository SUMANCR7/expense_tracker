
import 'package:equatable/equatable.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_summary.dart';

abstract class TransactionState extends Equatable{
  const TransactionState();

  @override
  List<Object?> get props => [];

}
class TransactionInitial extends TransactionState{}

class TransactionLoading extends TransactionState {}

class TransactionSuccess extends TransactionState{
  final int id;

  const TransactionSuccess(this.id);

  @override
  List<Object?> get props => [id];
}

class TransactionFailure extends TransactionState{
  final String message;
  const TransactionFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class TransactionsLoaded extends TransactionState{
  final List<TransactionEntity> transactions;
  final TransactionSummary summary;

  const TransactionsLoaded({
    required this.transactions,
    required this.summary,
});
  @override
  List<Object?> get props => [transactions, summary];
}

