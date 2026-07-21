import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/statement_summary.dart';
import 'package:pdf/widgets.dart' show TableHelper;

class PdfStatementService {
  PdfStatementService._();

  static final PdfStatementService instance =
      PdfStatementService._();

  Future<Uint8List> generateStatement(
    StatementSummary statement,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,

        build: (context) => [

pw.Text(
  statement.businessName,
  style: pw.TextStyle(
    fontSize: 22,
    fontWeight: pw.FontWeight.bold,
  ),
),

pw.SizedBox(height: 4),

pw.Text(
  'DenBook Debt Management Software',
  style: pw.TextStyle(
    fontSize: 14,
    fontWeight: pw.FontWeight.bold,
  ),
),

pw.SizedBox(height: 2),

pw.Text(
  'by Azztek Office Solutions',
  style: const pw.TextStyle(
    fontSize: 10,
  ),
),

pw.Divider(),

pw.SizedBox(height: 10),
          pw.Text(
            'CUSTOMER STATEMENT',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.Divider(),

          pw.SizedBox(height: 10),

          _info(
            'Customer',
            statement.customerName,
          ),

          _info(
            'Customer Code',
            statement.customerCode,
          ),

          _info(
            'Phone',
            statement.phone,
          ),

          _info(
            'Period',
            '${DateFormat('dd/MM/yyyy').format(statement.fromDate)}'
            ' - '
            '${DateFormat('dd/MM/yyyy').format(statement.toDate)}',
          ),

          pw.SizedBox(height: 20),

          _summaryTable(statement),

          pw.SizedBox(height: 20),

          _ledgerTable(statement),
        ],

        footer: (context) {
          return pw.Center(
            child: pw.Text(
              'Powered By Azztek OS | Custom Softwares | 0100 970 852',
              style: const pw.TextStyle(
                fontSize: 9,
              ),
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _info(
    String title,
    String value,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(
        bottom: 4,
      ),
      child: pw.Row(
        children: [

          pw.SizedBox(
            width: 110,
            child: pw.Text(
              '$title:',
              style: pw.TextStyle(
                fontWeight:
                    pw.FontWeight.bold,
              ),
            ),
          ),

          pw.Text(value),
        ],
      ),
    );
  }
    pw.Widget _summaryTable(
    StatementSummary statement,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(2),
      },
      children: [

        _summaryRow(
          'Opening Balance',
          statement.openingBalance,
        ),

        _summaryRow(
          'Total Debits',
          statement.totalDebits,
        ),

        _summaryRow(
          'Total Credits',
          statement.totalCredits,
        ),

        _summaryRow(
          'Closing Balance',
          statement.closingBalance,
        ),
      ],
    );
  }

  pw.TableRow _summaryRow(
    String title,
    double amount,
  ) {
    return pw.TableRow(
      children: [

        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),

        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              NumberFormat.currency(
                locale: 'en_KE',
                symbol: 'KSh ',
              ).format(amount),
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _ledgerTable(
    StatementSummary statement,
  ) {
    return TableHelper.fromTextArray(
      border: pw.TableBorder.all(),

      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
      ),

      headerDecoration: const pw.BoxDecoration(
        color: PdfColors.grey300,
      ),

      cellAlignment:
          pw.Alignment.centerLeft,

      headers: const [

        'Date',

        'Reference',

        'Description',

        'Debit',

        'Credit',

        'Balance',
      ],

      data: statement.entries.map((entry) {

        return [

          DateFormat(
            'dd/MM/yyyy',
          ).format(entry.date),

          entry.reference,

          entry.description,

          entry.debit == 0
              ? ''
              : entry.debit
                  .toStringAsFixed(2),

          entry.credit == 0
              ? ''
              : entry.credit
                  .toStringAsFixed(2),

          entry.runningBalance
              .toStringAsFixed(2),
        ];

      }).toList(),
    );
  }
  }