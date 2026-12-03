
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:intl/intl.dart';

class CsvExportService {
  Future<String> exportTransactions(
      List<TransactionEntity> transactions,
      ) async {
    final List<List<dynamic>> rows = [];

    rows.add([
      'ID',
      'Title',
      'Amount',
      'Type',
      'Category',
      'Date',
    ]);

    for (final transaction in transactions) {
      rows.add([
        transaction.id ?? '',
        transaction.title,
        transaction.amount,
        transaction.type.name,
        transaction.category,
        DateFormat('yyyy-MM-dd').format(transaction.date),
      ]);
    }

    final csvData = csv.encode(rows);

    final directory = await getApplicationDocumentsDirectory();

    final fileName =
        'transactions_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';

    final file = File('${directory.path}/$fileName');

    await file.writeAsString(csvData);

    return file.path;
  }
}
