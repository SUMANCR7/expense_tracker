import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_tracker/features/budget/domain/entities/budget_entity.dart';
import 'package:money_tracker/features/budget/presentation/bloc/budget_bloc.dart';
import 'package:money_tracker/features/budget/presentation/bloc/budget_event.dart';
import 'package:money_tracker/features/budget/presentation/bloc/budget_state.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_state.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final TextEditingController budgetController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // Load current month's budget
    final now = DateTime.now();

    context.read<BudgetBloc>().add(
      GetBudgetEvent(
          month: now.month,
          year: now.year),
    );
  }
  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    budgetController.dispose();
  }
  void saveBudget(){
    final amount = double.tryParse(budgetController.text.trim());

    if(amount == null || amount <= 0){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Please enter a valid budget amount'),));
    return;
    }

    final now = DateTime.now();

    final budget = BudgetEntity(
        amount: amount,
        month: now.month,
        year: now.year);

    context.read<BudgetBloc>().add(
      SaveBudgetEvent(budget),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Monthly Budget'),
      ),
      body: BlocConsumer<BudgetBloc, BudgetState>(

          listener: (context, state){
            if(state is BudgetLoaded){
              budgetController.text = state.budget?.amount.toStringAsFixed(0) ?? '';
            }
            if(state is BudgetError){
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(state.message),));
            }
          },
        builder: (context, budgetState){
            final budget = budgetState is BudgetLoaded ? budgetState.budget : null;
            
            final budgetAmount = budget?.amount ?? 0.0;
            
            return BlocBuilder<TransactionBloc, TransactionState>(
                builder: (context, transactionState){
                  double monthlyExpense = 0;

                  if(transactionState is TransactionsLoaded){
                    final now = DateTime.now();

                    monthlyExpense = transactionState.transactions.where((transaction){
                      return transaction.type == TransactionType.expense &&
                      transaction.date.month == now.month &&
                      transaction.date.year == now.year;
                    }).fold<double>(0,
                        (sum,transaction) => sum + transaction.amount,
                    );
                  }

                  final remainingBudget = budgetAmount - monthlyExpense;

                  final progress = budgetAmount > 0 ? (monthlyExpense / budgetAmount)
                      .clamp(0.0, 1.0).toDouble() : 0.0;

                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Budget for ${DateTime.now().month} /${DateTime.now().year}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: .bold,
                          ),
                          ),
                          SizedBox(height: 20,),
                      
                          //Budget Input
                          TextField(
                            controller: budgetController,
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Monthly Budget Amount',
                              hintText: 'Enter your budget',
                              prefixText: '৳',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          SizedBox(height: 12,),
                      
                          //Save Button
                          ElevatedButton(
                              onPressed: budgetState is BudgetLoading
                              ? null : saveBudget,
                              child: budgetState is BudgetLoading
                          ? CircularProgressIndicator() :
                                  Text('Save Budget')
                          ),
                      
                          SizedBox(height: 30,),
                      
                      // Budget Summary
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Monthly Budget',
                                style: TextStyle(fontSize: 16),
                              ),
                              SizedBox(height: 6,),
                              Text('৳ ${budgetAmount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: .bold,
                              ),
                              ),
                              SizedBox(height: 20,),
                              
                              Text('Total Expense'),
                              SizedBox(height: 5,),
                              Text('৳ ${monthlyExpense.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 20,
                                fontWeight: .bold,
                              ),
                              ),
                              SizedBox(height: 20,),

                              Text('Remaining Budget'),
                              SizedBox(height: 5,),
                              Text('৳ ${remainingBudget.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: remainingBudget >= 0 ? Colors.green : Colors.red,
                                fontSize: 20, fontWeight: .bold,
                              ),
                              ),

                              SizedBox(height: 20,),

                              Text('Budget Usage'),
                              SizedBox(height: 10,),

                              LinearProgressIndicator(
                                value: progress,
                                minHeight: 12,
                              ),
                              SizedBox(height: 8,),
                              
                              Text('${(progress * 100).toStringAsFixed(1)}% used',),
                              if(budgetAmount > 0 &&
                              monthlyExpense >= budgetAmount * .8 &&
                              monthlyExpense <= budgetAmount
                              )
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Center(
                                    child: Text('Warning! You have used 80% of your budget',
                                    style: TextStyle(
                                      color: Colors.orange,
                                      fontWeight: .bold,
                                    ),
                                    ),
                                  ),
                                ),
                              if(budgetAmount > 0 &&
                              monthlyExpense > budgetAmount
                              )
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text('You have exceeded your monthly budget!',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: .bold
                                  ),
                                  ),
                                ),

                            ],

                          )
                      
                        ],
                      ),
                    ),
                  );

                });
        },

      ),
    );
  }
}
