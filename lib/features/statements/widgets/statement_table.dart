import 'package:flutter/material.dart';

import '../../../models/statement_summary.dart';

class StatementTable extends StatelessWidget {
  final StatementSummary statement;

  const StatementTable({
    super.key,
    required this.statement,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowHeight: 48,
        dataRowMinHeight: 46,
        dataRowMaxHeight: 46,
        columnSpacing: 32,
        columns: const [
          DataColumn(
            label: Text('Date'),
          ),
          DataColumn(
            label: Text('Reference'),
          ),
          DataColumn(
            label: Text('Description'),
          ),
          DataColumn(
            numeric: true,
            label: Text('Debit'),
          ),
          DataColumn(
            numeric: true,
            label: Text('Credit'),
          ),
          DataColumn(
            numeric: true,
            label: Text('Balance'),
          ),
        ],
        rows: statement.entries.map((entry) {
          return DataRow(
            cells: [
              DataCell(
  Text(
    '${entry.date.day.toString().padLeft(2, '0')}/'
    '${entry.date.month.toString().padLeft(2, '0')}/'
    '${entry.date.year}',
  ),
),

              DataCell(
                Text(entry.reference),
              ),

              DataCell(
                Text(entry.description),
              ),

              DataCell(
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
  entry.debit == 0
      ? ''
      : 'KSh ${entry.debit.toStringAsFixed(2)}',
),
                ),
              ),

              DataCell(
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
  entry.credit == 0
      ? ''
      : 'KSh ${entry.credit.toStringAsFixed(2)}',
),
                ),
              ),

              DataCell(
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
  'KSh ${entry.runningBalance.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}