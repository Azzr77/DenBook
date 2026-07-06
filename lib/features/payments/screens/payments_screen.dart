import 'package:flutter/material.dart';

import '../dialogs/receive_payment_dialog.dart';
import '../widgets/payment_list.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({
    super.key,
  });

  @override
  State<PaymentsScreen> createState() =>
      _PaymentsScreenState();
}

class _PaymentsScreenState
    extends State<PaymentsScreen> {
  final GlobalKey<PaymentListState>
      _listKey =
      GlobalKey<PaymentListState>();

  final TextEditingController
      _searchController =
      TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _receivePayment() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const ReceivePaymentDialog(),
    );

    if (!mounted) return;

    if (result == true) {
      _listKey.currentState?.refresh();

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Payment recorded successfully.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding:
            const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Payments',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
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

            const SizedBox(height: 20),

            TextField(
              controller:
                  _searchController,
              decoration:
                  InputDecoration(
                hintText:
                    'Search payments...',
                prefixIcon:
                    const Icon(
                  Icons.search,
                ),
                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
              ),
              onChanged: (_) {
                setState(() {});
              },
            ),

            const SizedBox(height: 20),

            Expanded(
              child: PaymentList(
                key: _listKey,
                search:
                    _searchController
                        .text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}