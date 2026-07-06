import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/payment.dart';
import 'edit_payment_dialog.dart';
import '../../../core/services/payment_service.dart';

class PaymentDetailsDialog extends StatelessWidget {
  final Payment payment;

  const PaymentDetailsDialog({
    super.key,
    required this.payment,
  });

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

  String _dateTime(DateTime date) {
    return DateFormat(
      'dd MMM yyyy • HH:mm',
    ).format(date);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Payment Details',
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [

              _DetailRow(
                label: 'Reference',
                value: payment.reference,
              ),

              _DetailRow(
                label: 'Customer ID',
                value: payment.customerId.toString(),
              ),

              _DetailRow(
                label: 'Debt ID',
                value: payment.debtId.toString(),
              ),

              _DetailRow(
                label: 'Amount Paid',
                value: _money(payment.amount),
              ),

              _DetailRow(
                label: 'Payment Date',
                value: _date(payment.paymentDate),
              ),

              _DetailRow(
                label: 'Recorded',
                value: _dateTime(payment.createdAt),
              ),

              if (payment.notes != null &&
                  payment.notes!.trim().isNotEmpty) ...[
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
                  padding:
                      const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius:
                        BorderRadius.circular(8),
                  ),
                  child: Text(
                    payment.notes!,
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
        builder: (_) => EditPaymentDialog(
          payment: payment,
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
        title: const Text(
          'Delete Payment',
        ),
        content: const Text(
          'Are you sure you want to delete this payment?\n\n'
          'The payment amount will be added back to the debt balance.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await PaymentService.instance.deletePayment(
        payment,
      );

      if (!context.mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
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
      padding:
          const EdgeInsets.only(bottom: 14),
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