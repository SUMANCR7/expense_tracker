

//import 'package:expense_tracker/features/transactions/domain/entities/transaction_entity.dart';

import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity{
  const TransactionModel({
    super.id,
    required super.title,
    required super.amount,
    required super.type,
    required super.category,
    required super.date,
});

  //-- Create TransactionModel from Map
factory TransactionModel.fromMap(
    Map<String, dynamic> map,
    ){
  return TransactionModel(
    id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.values.firstWhere(
          (e) => e.name == map['type'],
      ),
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
  );
    }

    //--- TransactionModel convert into Map
Map<String,dynamic> toMap(){
  return{
    'id' : id,
    'title' : title,
    'amount' : amount,
    'type' : type.name,
    'category' : category,
    'date' : date.toIso8601String(),
  };
}
}