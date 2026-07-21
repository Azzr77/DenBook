import 'package:flutter/material.dart';

import '../../../core/printing/print_service.dart';
import '../../../core/services/customer_service.dart';
import '../../../core/services/statement_service.dart';

import '../../../models/customer.dart';
import '../../../models/statement_summary.dart';

import '../widgets/statement_table.dart';

class StatementScreen extends StatefulWidget {
  const StatementScreen({
    super.key,
  });

  @override
  State<StatementScreen> createState() =>
      _StatementScreenState();
}

class _StatementScreenState
    extends State<StatementScreen> {
  final StatementService _statementService =
      StatementService.instance;

  List<Customer> _customers = [];

  Customer? _selectedCustomer;

  StatementSummary? _statement;

  bool _loading = true;

  DateTime _fromDate = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );

  DateTime _toDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    final customers =
        await CustomerService.instance
            .getAllCustomers();

    if (!mounted) return;

    setState(() {
      _customers = customers;
      _loading = false;
    });
  }

  Future<void> _generateStatement() async {
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a customer.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final statement =
          await _statementService.generateStatement(
        customer: _selectedCustomer!,
        fromDate: _fromDate,
        toDate: _toDate,
      );

      if (!mounted) return;

      setState(() {
        _statement = statement;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer Statements',
            style: Theme.of(context)
                .textTheme
                .headlineMedium,
          ),

          const SizedBox(height: 24),

          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<Customer>(
                      initialValue: _selectedCustomer,
                      decoration: const InputDecoration(
                        labelText: 'Customer',
                        border: OutlineInputBorder(),
                      ),
                      items: _customers.map((customer) {
                        return DropdownMenuItem(
                          value: customer,
                          child: Text(customer.fullName),
                        );
                      }).toList(),
                      onChanged: (customer) {
                        setState(() {
                          _selectedCustomer = customer;
                        });
                      },
                    ),
                  ),

                  const SizedBox(width: 20),

                  Expanded(
                    flex: 2,
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(),
                      ),
                      title: const Text('From'),
                      subtitle: Text(
                        '${_fromDate.day}/${_fromDate.month}/${_fromDate.year}',
                      ),
                      trailing: const Icon(Icons.calendar_month),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _fromDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (date != null) {
                          setState(() {
                            _fromDate = date;
                          });
                        }
                      },
                    ),
                  ),

                  const SizedBox(width: 20),

                  Expanded(
                    flex: 2,
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(),
                      ),
                      title: const Text('To'),
                      subtitle: Text(
                        '${_toDate.day}/${_toDate.month}/${_toDate.year}',
                      ),
                      trailing: const Icon(Icons.calendar_month),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _toDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (date != null) {
                          setState(() {
                            _toDate = date;
                          });
                        }
                      },
                    ),
                  ),

                  const SizedBox(width: 20),

                  ElevatedButton.icon(
                    onPressed: _loading
                        ? null
                        : _generateStatement,
                    icon: const Icon(
                      Icons.receipt_long,
                    ),
                    label: const Text(
                      'Generate',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _statement == null
                    ? const Center(
                        child: Text(
                          'Generate a statement to begin.',
                          style: TextStyle(
                            fontSize: 18,
                          ),
                        ),
                      )
                    : Card(
                        elevation: 2,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Customer Statement',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                              ),

                              const SizedBox(height: 20),

                              Row(
                                children: [
                                  Expanded(
                                    child: _infoRow(
                                      'Customer',
                                      _statement!.customerName,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: _infoRow(
                                      'Customer Code',
                                      _statement!.customerCode,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              Row(
                                children: [
                                  Expanded(
                                    child: _infoRow(
                                      'Phone',
                                      _statement!.phone,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: _infoRow(
                                      'Statement Period',
                                      '${_statement!.fromDate.day.toString().padLeft(2, '0')}/'
                                      '${_statement!.fromDate.month.toString().padLeft(2, '0')}/'
                                      '${_statement!.fromDate.year}'
                                      ' - '
                                      '${_statement!.toDate.day.toString().padLeft(2, '0')}/'
                                      '${_statement!.toDate.month.toString().padLeft(2, '0')}/'
                                      '${_statement!.toDate.year}',
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 24),

                              Row(
                                children: [
                                  const Spacer(),

                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      await PrintService.instance
                                          .previewStatement(
                                        _statement!,
                                      );
                                    },
                                    icon: const Icon(Icons.print),
                                    label: const Text('Print'),
                                  ),

                                  const SizedBox(width: 12),

                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      await PrintService.instance
                                          .previewStatement(
                                        _statement!,
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.picture_as_pdf,
                                    ),
                                    label: const Text('PDF'),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 24),

                              Card(
                                elevation: 1,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.all(20),
                                  child: Column(
                                    children: [
                                      _summaryRow(
                                        'Opening Balance',
                                        _statement!
                                            .openingBalance,
                                      ),

                                      const Divider(),

                                      _summaryRow(
                                        'Total Debits',
                                        _statement!
                                            .totalDebits,
                                      ),

                                      const Divider(),

                                      _summaryRow(
                                        'Total Credits',
                                        _statement!
                                            .totalCredits,
                                      ),

                                      const Divider(),

                                      _summaryRow(
                                        'Closing Balance',
                                        _statement!
                                            .closingBalance,
                                        bold: true,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              StatementTable(
                                statement: _statement!,
                              ),
                            ],
                          ),
                        ),
                      ),
          ),
        ],
      ),
    ),
  );
}

  Widget _summaryRow(
    String title,
    double amount, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: bold
                    ? FontWeight.bold
                    : FontWeight.w500,
              ),
            ),
          ),
          Text(
            'KSh ${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: bold
                  ? FontWeight.bold
                  : FontWeight.w600,
              fontSize: bold ? 18 : 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$title:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}