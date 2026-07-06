import 'package:flutter/material.dart';

import '../../../core/services/payment_service.dart';
import '../../../models/payment.dart';

import 'payment_card.dart';

class PaymentList extends StatefulWidget {
  final String search;

  const PaymentList({
    super.key,
    this.search = '',
  });

  @override
  State<PaymentList> createState() =>
      PaymentListState();
}

class PaymentListState
    extends State<PaymentList> {
  late Future<List<Payment>> _future;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  void _loadPayments() {
    _future =
        PaymentService.instance.getAllPayments();
  }

  void refresh() {
    setState(() {
      _loadPayments();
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
          return Center(
            child: Text(
              snapshot.error.toString(),
            ),
          );
        }

        var payments =
            snapshot.data ?? [];

        if (widget.search.isNotEmpty) {
          final keyword =
              widget.search.toLowerCase();

          payments = payments.where((payment) {
            return payment.reference
                .toLowerCase()
                .contains(keyword);
          }).toList();
        }

        if (payments.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.payments_outlined,
                  size: 70,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'No payments found.',
                  style: TextStyle(
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          itemCount: payments.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: 8),
          itemBuilder: (context, index) {
            return PaymentCard(
              payment: payments[index],
            );
          },
        );
      },
    );
  }
}