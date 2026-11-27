
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_summary.dart';

class CalculateTransactionSummary {
  TransactionSummary call(List<TransactionEntity> transactions){
    double totalIncome = 0;
    double totalExpense = 0;

    for(var transaction in transactions){
      if(transaction.type == TransactionType.income){
        totalIncome = totalIncome + transaction.amount;
      }else{
        totalExpense = totalExpense + transaction.amount;
      }
    }
    final totalBalance = totalIncome - totalExpense;

    return TransactionSummary(
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        totalBalance: totalBalance,
    );
  }
}