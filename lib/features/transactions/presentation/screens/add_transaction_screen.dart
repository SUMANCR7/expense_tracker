
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_state.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  // Text Controllers
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final categoryController = TextEditingController();

  bool _isSubmitting = false;

  // Default transaction type
  String selectedType = 'expense';

  // Save Transaction Method
  void saveTransaction() {

    print('SAVE BUTTON CLICKED');
    print('Selected Type: $selectedType');

    if(_isSubmitting) return;

    final title = titleController.text.trim();
    final amount = double.tryParse(amountController.text.trim());
    final category = categoryController.text.trim();

    print('Title: $title');
    print('Amount: $amount');
    print('Category: $category');

    // Validation
    if (title.isEmpty ||
        amount == null ||
        amount <= 0 ||
        category.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid transaction details'),
        ),
      );
      return;
    }

    // Create Transaction Entity
    final transaction = TransactionEntity(
      title: title,
      amount: amount,
      type: selectedType == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      category: category,
      date: DateTime.now(),
    );


setState(() {
  _isSubmitting = true;
});
    // Send Event to BLoC
    context.read<TransactionBloc>().add(
      AddTransactionEvent(transaction),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    categoryController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TransactionBloc, TransactionState>(
      listener: (context, state) {
        // Success
        if (state is TransactionSuccess) {
          Navigator.pop(context, true);
        }

        // Failure
        if (state is TransactionFailure) {
          setState(() {
            _isSubmitting = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
            ),
          );
        }
      },

      builder: (context, state) {
        final isLoading = state is TransactionLoading || _isSubmitting;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Add Transaction'),
          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),

            child: Column(
              children: [
                // Transaction Title
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Transaction Title',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                // Amount
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                // Category
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                // Transaction Type
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Transaction Type',
                    border: OutlineInputBorder(),
                  ),

                  items: const [
                    DropdownMenuItem(
                      value: 'income',
                      child: Text('Income'),
                    ),
                    DropdownMenuItem(
                      value: 'expense',
                      child: Text('Expense'),
                    ),
                  ],

                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedType = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 24),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    //onPressed: isLoading ? null : saveTransaction,
onPressed: (){
  print('BUTTON PRESSED');
  saveTransaction();
},
                    child: isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                        : const Text('Save Transaction'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
