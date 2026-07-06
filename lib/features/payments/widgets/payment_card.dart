import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/payment.dart';
import '../dialogs/payment_details_dialog.dart';

class PaymentCard extends StatelessWidget {
  final Payment payment;

  const PaymentCard({
    super.key,
    required this.payment,
  });

  String get _formattedAmount {
    return NumberFormat.currency(
      symbol: 'KSh ',
      decimalDigits: 2,
    ).format(payment.amount);
  }

  String get _formattedDate {
    return DateFormat(
      'dd MMM yyyy',
    ).format(payment.paymentDate);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(
            Icons.payments,
          ),
        ),
        title: Text(
          payment.reference,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(_formattedAmount),
            Text(
              _formattedDate,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
        trailing: const Icon(
          Icons.chevron_right,
        ),
        onTap: () {
  showDialog(
    context: context,
    builder: (_) => PaymentDetailsDialog(
      payment: payment,
    ),
  );
},
      ),
    );
  }
}