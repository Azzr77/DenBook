import 'package:flutter/material.dart';

import '../../../models/customer.dart';

class ReportsTable extends StatelessWidget {
  final List<Customer> reports;

  const ReportsTable({
    super.key,
    required this.reports,
  });

  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) {
      return const Card(
        child: Center(
          child: Text(
            'No report generated.',
            style: TextStyle(
              fontSize: 16,
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: SingleChildScrollView(
        child: DataTable(
          columnSpacing: 30,
          headingRowHeight: 45,
          columns: const [
            DataColumn(
              label: Text(
                'Code',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Customer',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Phone',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              numeric: true,
              label: Text(
                'Balance',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          rows: reports.map((customer) {
            return DataRow(
              cells: [
                DataCell(
                  Text(customer.customerCode),
                ),
                DataCell(
                  Text(customer.fullName),
                ),
                DataCell(
                  Text(customer.phone),
                ),
                DataCell(
                  Text(
                    'KSh ${customer.balance.toStringAsFixed(2)}',
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}