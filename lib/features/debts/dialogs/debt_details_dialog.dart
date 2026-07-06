import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/customer.dart';
import '../../../models/debt.dart';
import 'edit_debt_dialog.dart';
import '../../../core/services/debt_service.dart';

class DebtDetailsDialog extends StatelessWidget {
  final Debt debt;
  final Customer customer;

  const DebtDetailsDialog({
    super.key,
    required this.debt,
    required this.customer,
  });

  String get _status {
    if (debt.isPaid) {
      return 'Paid';
    }

    if (debt.dueDate.isBefore(DateTime.now())) {
      return 'Overdue';
    }

    return 'Outstanding';
  }

  Color get _statusColor {
    if (debt.isPaid) {
      return Colors.green;
    }

    if (debt.dueDate.isBefore(DateTime.now())) {
      return Colors.red;
    }

    return Colors.orange;
  }

  String _money(double value) {
    return NumberFormat.currency(
      symbol: 'KSh ',
      decimalDigits: 2,
    ).format(value);
  }

  String _date(DateTime date) {
    return DateFormat(
      'dd MMM yyyy',
    ).format(date);
  }
    @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Debt Details',
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(
                label: 'Reference',
                value: debt.reference,
              ),

              _DetailRow(
                label: 'Customer',
                value: customer.fullName,
              ),

              _DetailRow(
                label: 'Description',
                value: debt.description,
              ),

              _DetailRow(
                label: 'Original Amount',
                value: _money(
                  debt.amount,
                ),
              ),

              _DetailRow(
                label: 'Outstanding Balance',
                value: _money(
                  debt.balance,
                ),
              ),

              _DetailRow(
                label: 'Debt Date',
                value: _date(
                  debt.debtDate,
                ),
              ),

              _DetailRow(
                label: 'Due Date',
                value: _date(
                  debt.dueDate,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Text(
                    'Status:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Chip(
                    backgroundColor:
                          _statusColor.withValues(alpha: 0.15),
                    side: BorderSide(
                      color: _statusColor,
                    ),
                    label: Text(
                      _status,
                      style: TextStyle(
                        color: _statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              if (debt.notes != null &&
                  debt.notes!.trim().isNotEmpty) ...[
                const SizedBox(height: 20),

                const Text(
                  'Notes',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 8),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius:
                        BorderRadius.circular(8),
                  ),
                  child: Text(
                    debt.notes!,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButton.icon(
          onPressed: () async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => EditDebtDialog(
      debt: debt,
    ),
  );

  if (!context.mounted) return;

  if (result == true) {
    Navigator.pop(context, true);
  }
},
          icon: const Icon(Icons.edit),
          label: const Text(
            'Edit',
          ),
        ),

        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
          ),
          onPressed: () async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Delete Debt'),
      content: const Text(
        'Are you sure you want to permanently delete this debt?\n\n'
        'This action cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context, false);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context, true);
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirm != true) return;

  try {
    await DebtService.instance.deleteDebt(
      debt.id!,
    );

    if (!context.mounted) return;

    Navigator.pop(context, true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Debt deleted successfully.',
        ),
      ),
    );
  } catch (e) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString()),
      ),
    );
  }
},
          icon: const Icon(Icons.delete),
          label: const Text(
            'Delete',
          ),
        ),

        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text(
            'Close',
          ),
        ),
      ],
    );
  }
}
  class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 14,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}