import 'package:flutter/material.dart';

import '../../../core/services/debt_service.dart';
import '../../../models/debt.dart';
import '../../customers/dialogs/customer_picker_dialog.dart';
import '../dialogs/record_debt_dialog.dart';
import '../../../models/customer.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  bool outstandingOnly = false;

  Future<void> _recordDebt() async {
  final Customer? customer =
      await showDialog<Customer>(
    context: context,
    builder: (_) => const CustomerPickerDialog(),
  );

  if (!mounted || customer == null) return;

  final result = await showDialog<bool>(
    context: context,
    builder: (_) => RecordDebtDialog(
      customer: customer,
    ),
  );

  if (result == true) {
    setState(() {});
  }
}

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor:
                    color.withValues(alpha: .12),
                child: Icon(
                  icon,
                  color: color,
                  size: 30,
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        _summaryCard(
          title: "Outstanding Balance",
          value: "KSh 0.00",
          color: Colors.red,
          icon: Icons.account_balance_wallet,
        ),

        const SizedBox(width: 18),

        _summaryCard(
          title: "Total Debts",
          value: "0",
          color: Colors.blue,
          icon: Icons.receipt_long,
        ),

        const SizedBox(width: 18),

        _summaryCard(
          title: "Overdue",
          value: "0",
          color: Colors.orange,
          icon: Icons.warning_amber,
        ),
      ],
    );
  }

  Widget _buildToolbar() {
  return Row(
    children: [
      Expanded(
        child: SizedBox(
          height: 45,
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText:
                  "Search customer or reference...",
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
      ),

      const SizedBox(width: 20),

      FilterChip(
        label: const Text(
          "Outstanding Only",
        ),
        selected: outstandingOnly,
        onSelected: (value) {
          setState(() {
            outstandingOnly = value;
          });
        },
      ),

      const SizedBox(width: 20),

      ElevatedButton.icon(
        onPressed: _recordDebt,
        icon: const Icon(Icons.add_card),
        label: const Text("Record Debt"),
      ),
    ],
  );
}

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            "Debt Management",
            style:
                Theme.of(context).textTheme.headlineMedium,
          ),

          const SizedBox(height: 24),

          _buildSummaryCards(),

          const SizedBox(height: 24),

          _buildToolbar(),

          const SizedBox(height: 24),
                    Expanded(
            child: Card(
              elevation: 2,
              child: FutureBuilder<List<Debt>>(
                future: DebtService.instance.getAllDebts(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child:
                          CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        snapshot.error.toString(),
                        style: const TextStyle(
                          color: Colors.red,
                        ),
                      ),
                    );
                  }

                  List<Debt> debts =
                      snapshot.data ?? [];

                  if (_searchController
                      .text
                      .trim()
                      .isNotEmpty) {
                    final search =
                        _searchController.text
                            .toLowerCase();

                    debts = debts.where((d) {
                      return d.reference
                              .toLowerCase()
                              .contains(search) ||
                          d.description
                              .toLowerCase()
                              .contains(search);
                    }).toList();
                  }

                  if (outstandingOnly) {
                    debts = debts
                        .where(
                          (d) => d.balance > 0,
                        )
                        .toList();
                  }

                  if (debts.isEmpty) {
                    return const Center(
                      child: Text(
                        "No debts found.",
                        style: TextStyle(
                          fontSize: 18,
                        ),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding:
                        const EdgeInsets.all(16),
                    child: DataTable(
                      columnSpacing: 28,
                      headingRowHeight: 50,
                      dataRowMinHeight: 36,
                      columns: const [
                        DataColumn(
                          label: Text("Reference"),
                        ),
                        DataColumn(
                          label: Text("Description"),
                        ),
                        DataColumn(
                          label: Text("Amount"),
                        ),
                        DataColumn(
                          label: Text("Balance"),
                        ),
                        DataColumn(
                          label: Text("Due Date"),
                        ),
                        DataColumn(
                          label: Text("Status"),
                        ),
                      ],
                      rows: debts.map((debt) {
                        final paid =
                            debt.balance <= 0 ||
                                debt.isPaid;

                        return DataRow(
                          onSelectChanged: (_) {
                            // next part
                          },
                          cells: [
                            DataCell(
                              Text(debt.reference),
                            ),
                            DataCell(
                              Text(
                                debt.description,
                              ),
                            ),
                            DataCell(
                              Text(
                                debt.amount
                                    .toStringAsFixed(
                                        2),
                              ),
                            ),
                            DataCell(
                              Text(
                                debt.balance
                                    .toStringAsFixed(
                                        2),
                              ),
                            ),
                            DataCell(
                              Text(
                                "${debt.dueDate.day}/${debt.dueDate.month}/${debt.dueDate.year}",
                              ),
                            ),
                            DataCell(
                              Chip(
                                label: Text(
                                  paid
                                      ? "Paid"
                                      : "Outstanding",
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}