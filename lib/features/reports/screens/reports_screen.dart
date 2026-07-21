import 'package:flutter/material.dart';

import '../../../core/services/report_service.dart';

import '../widgets/reports_table.dart';

import '../../../models/customer.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
  });

  @override
  State<ReportsScreen> createState() =>
      _ReportsScreenState();
}

class _ReportsScreenState
    extends State<ReportsScreen> {
  final ReportService _service =
      ReportService.instance;

  final List<String> _reportTypes = [
    'Outstanding Debts',
    'Payments',
    'Customer Balances',
  ];

  String _selectedReport =
      'Outstanding Debts';

  DateTime? _fromDate;

  DateTime? _toDate;

  List<Customer> _results = [];
  bool _loading = false;

  Future<void> _pickFromDate() async {
    final picked =
        await showDatePicker(
      context: context,
      initialDate:
          _fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      _fromDate = picked;
    });
  }

  Future<void> _pickToDate() async {
    final picked =
        await showDatePicker(
      context: context,
      initialDate:
          _toDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      _toDate = picked;
    });
  }

  Future<void> _generate() async {
    setState(() {
      _loading = true;
    });

    final data =
        await _service.generateReport(
      reportType: _selectedReport,
      fromDate: _fromDate,
      toDate: _toDate,
    );

    if (!mounted) return;

    setState(() {
      _results = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            'Reports',
            style: Theme.of(context)
                .textTheme
                .headlineMedium,
          ),

          const SizedBox(height: 30),

          Card(
            child: Padding(
              padding:
                  const EdgeInsets.all(
                20,
              ),
              child: Column(
                children: [
                  DropdownButtonFormField<
                      String>(
                    initialValue:
                        _selectedReport,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Report Type',
                      border:
                          OutlineInputBorder(),
                    ),
                    items:
                        _reportTypes.map(
                      (type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      },
                    ).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedReport =
                            value!;
                      });
                    },
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              _pickFromDate,
                          icon: const Icon(
                            Icons.calendar_today,
                          ),
                          label: Text(
                            _fromDate ==
                                    null
                                ? 'From Date'
                                : _fromDate!
                                    .toString()
                                    .split(
                                      ' ',
                                    )
                                    .first,
                          ),
                        ),
                      ),

                      const SizedBox(
                        width: 16,
                      ),

                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              _pickToDate,
                          icon: const Icon(
                            Icons.calendar_today,
                          ),
                          label: Text(
                            _toDate ==
                                    null
                                ? 'To Date'
                                : _toDate!
                                    .toString()
                                    .split(
                                      ' ',
                                    )
                                    .first,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  SizedBox(
                    width:
                        double.infinity,
                    child:
                        ElevatedButton.icon(
                      onPressed:
                          _loading
                              ? null
                              : _generate,
                      icon:
                          const Icon(
                        Icons.analytics,
                      ),
                      label: Text(
                        _loading
                            ? 'Generating...'
                            : 'Generate Report',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          Expanded(
            child: ReportsTable(
              reports: _results,
            ),
          ),
        ],
      ),
    );
  }
}