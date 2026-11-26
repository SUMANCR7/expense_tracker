

import 'package:equatable/equatable.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';

abstract class TransactionEvent extends Equatable{
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

class AddTransactionEvent extends TransactionEvent{
  final TransactionEntity transaction;
  const AddTransactionEvent(this.transaction);

  @override
  List<Object?> get props => [transaction];

}

class LoadTransactionsEvent extends TransactionEvent{
  const LoadTransactionsEvent();
}

class UpdateTransactionEvent extends TransactionEvent{
  final TransactionEntity transaction;

  const UpdateTransactionEvent(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class DeleteTransactionEvent extends TransactionEvent{
  final int id;
  const DeleteTransactionEvent(this.id);

  @override
  List<Object?> get props => [id];
}
