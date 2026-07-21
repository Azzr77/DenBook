import 'package:flutter/material.dart';

import '../../../models/customer.dart';

import '../../customers/dialogs/customer_picker_dialog.dart';

import '../dialogs/receive_payment_dialog.dart';
import '../widgets/payment_list.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() =>
      _PaymentsScreenState();
}

class _PaymentsScreenState
    extends State<PaymentsScreen> {
  final GlobalKey<PaymentListState> _listKey =
      GlobalKey<PaymentListState>();

  final TextEditingController _searchController =
      TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _receivePayment() async {
    final Customer? customer =
        await showDialog<Customer>(
      context: context,
      builder: (_) =>
          const CustomerPickerDialog(),
    );

    if (!mounted || customer == null) {
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (_) =>
          ReceivePaymentDialog(
        customer: customer,
      ),
    );

    if (result == true) {
      _listKey.currentState?.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Payments',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium,
              ),

              const Spacer(),

              SizedBox(
                width: 320,
                child: TextField(
                  controller:
                      _searchController,
                  decoration:
                      const InputDecoration(
                    hintText:
                        'Search payments...',
                    prefixIcon:
                        Icon(Icons.search),
                    border:
                        OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    _listKey.currentState
                        ?.refresh();
                  },
                ),
              ),

              const SizedBox(width: 16),

              ElevatedButton.icon(
                onPressed:
                    _receivePayment,
                icon: const Icon(
                  Icons.payments,
                ),
                label: const Text(
                  'Receive Payment',
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Expanded(
            child: Card(
              elevation: 2,
              child: Padding(
                padding:
                    const EdgeInsets.all(
                        16),
                child: PaymentList(
                  key: _listKey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}