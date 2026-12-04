
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:money_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfExportService {
  Future<String> exportTransactions(
      List<TransactionEntity> transactions,
      ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text('Expense Tracker Report',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
          ),
          ),
          pw.SizedBox(height: 20),
          
          pw.Text('Generated : ${DateFormat('dd MMM yyyy').format(DateTime.now())}',
          ),

          pw.SizedBox(height: 20),

          pw.TableHelper.fromTextArray(
              headers: [
                'Title',
                'Amount',
                'Type',
                'Category',
                'Date',
              ],
              data: transactions.map((transaction){
                return [
                  transaction.title,
                  transaction.amount.toString(),
                  transaction.type..name,
                  transaction.category,
                  DateFormat('dd-MM-yyyy').format(transaction.date),
                ];
              }).toList(),
          )

        ]
      )
    );
    final directory = await getApplicationDocumentsDirectory();

    final fileName =
        'expense_report_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf';

  final file = File('${directory.path}/$fileName');

  await file.writeAsBytes(await pdf.save());

  return file.path;
  }
}