import 'package:flutter/material.dart';

import '../../../models/customer.dart';
import '../../../shared/utils/currency_formatter.dart';

class TransactionHistoryCard extends StatelessWidget {
  final Customer customer;

  const TransactionHistoryCard({
    super.key,
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Transactions',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 36,
                headingRowHeight: 52,
                dataRowMinHeight: 56,
                columns: const [
                  DataColumn(
                    label: Text(
                      'Date',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Reference',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Description',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  DataColumn(
                    numeric: true,
                    label: Text(
                      'Debit',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  DataColumn(
                    numeric: true,
                    label: Text(
                      'Credit',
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
                rows: [
                  DataRow(
                    cells: [
                      DataCell(
                        Text(
                          "${customer.createdAt.day}/${customer.createdAt.month}/${customer.createdAt.year}",
                        ),
                      ),
                      const DataCell(
                        Text("OPEN"),
                      ),
                      const DataCell(
                        Text("Customer Account Created"),
                      ),
                      DataCell(
                        Text(
                          CurrencyFormatter.format(0),
                        ),
                      ),
                      DataCell(
                        Text(
                          CurrencyFormatter.format(0),
                        ),
                      ),
                      DataCell(
                        Text(
                          CurrencyFormatter.format(
                            customer.balance,
                          ),
                          style: TextStyle(
                            color: customer.balance > 0
                                ? Colors.red
                                : Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Center(
              child: Text(
                "Debt and payment transactions will appear here.",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}