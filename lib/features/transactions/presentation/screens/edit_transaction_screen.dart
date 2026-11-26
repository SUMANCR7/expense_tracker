
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:money_tracker/features/transactions/presentation/bloc/transaction_state.dart';

class EditTransactionScreen extends StatefulWidget {
  final TransactionEntity transaction;

  const EditTransactionScreen({
    super.key,
    required this.transaction,
  });

  @override
  State<EditTransactionScreen> createState() =>
      _EditTransactionScreenState();
}

class _EditTransactionScreenState
    extends State<EditTransactionScreen> {

  late final TextEditingController titleController;
  late final TextEditingController amountController;
  late final TextEditingController categoryController;

  late String selectedType;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    print('Title: ${widget.transaction.title}');
    print('Amount: ${widget.transaction.amount}');
    print('Category: ${widget.transaction.category}');
    print('Type: ${widget.transaction.type}');

    titleController = TextEditingController(
      text: widget.transaction.title,
    );

    amountController = TextEditingController(
      text: widget.transaction.amount.toString(),
    );

    categoryController = TextEditingController(
      text: widget.transaction.category,
    );

    selectedType = widget.transaction.type.name;
  }

  void updateTransaction() {
    if (_isSubmitting) return;

    final title = titleController.text.trim();
    final amount = double.tryParse(amountController.text.trim());
    final category = categoryController.text.trim();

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

    final updatedTransaction = TransactionEntity(
      id: widget.transaction.id,
      title: title,
      amount: amount,
      type: selectedType == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      category: category,
      date: widget.transaction.date,
    );

    setState(() {
      _isSubmitting = true;
    });

    context.read<TransactionBloc>().add(
      UpdateTransactionEvent(updatedTransaction),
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

        print('Current State: ${state.runtimeType}');

        if (state is TransactionSuccess && _isSubmitting) {
          print('Success received. Closing Edit Screen...');

          Navigator.pop(context, true);
        }
        if (state is TransactionsLoaded && _isSubmitting) {
          Navigator.pop(context, true);
        }

        if (state is TransactionFailure) {
          print('Failure: ${state.message}');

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
        final isLoading =
            state is TransactionLoading || _isSubmitting;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Edit Transaction'),
          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Transaction Title',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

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

                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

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

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : updateTransaction,
                    child: isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                        : const Text('Update Transaction'),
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
