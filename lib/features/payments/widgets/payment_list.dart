import 'package:flutter/material.dart';

import '../../../core/services/payment_service.dart';
import '../../../models/payment.dart';
import 'payment_card.dart';

class PaymentList extends StatefulWidget {
  final ValueChanged<Payment>? onPaymentTap;

  const PaymentList({
    super.key,
    this.onPaymentTap,
  });

  @override
  State<PaymentList> createState() => PaymentListState();
}

class PaymentListState extends State<PaymentList> {
  late Future<List<Payment>> _future;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  void refresh() {
    setState(() {
      _future = PaymentService.instance.getAllPayments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Payment>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                snapshot.error.toString(),
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          );
        }

        final payments = snapshot.data ?? [];

        if (payments.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'No payments found.',
                  style: TextStyle(
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics:
              const NeverScrollableScrollPhysics(),
          itemCount: payments.length,
          separatorBuilder: (_, __) =>
              const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final payment = payments[index];

            return PaymentCard(
              payment: payment,
              onTap: () =>
                  widget.onPaymentTap?.call(payment),
            );
          },
        );
      },
    );
  }
}