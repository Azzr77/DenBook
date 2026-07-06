import 'package:flutter/material.dart';

import '../../../core/services/debt_service.dart';
import '../../../models/debt.dart';
import 'debt_card.dart';

class DebtList extends StatefulWidget {
  final int customerId;
  final bool outstandingOnly;
  final ValueChanged<Debt>? onDebtTap;

  const DebtList({
    super.key,
    required this.customerId,
    this.outstandingOnly = false,
    this.onDebtTap,
  });

  @override
  State<DebtList> createState() => DebtListState();
}

class DebtListState extends State<DebtList> {
  late Future<List<Debt>> _future;

  @override
  void initState() {
    super.initState();
    _loadDebts();
  }

  void _loadDebts() {
    print(
      'DebtList -> Loading debts for customer ${widget.customerId}',
    );

    _future = widget.outstandingOnly
        ? DebtService.instance.getOutstandingDebts(
            widget.customerId,
          )
        : DebtService.instance.getCustomerDebts(
            widget.customerId,
          );
  }

  /// Refresh after add/edit/delete
  void refresh() {
    setState(() {
      _loadDebts();
    });
  }

  @override
  Widget build(BuildContext context) {
    print('DebtList -> build()');

    return FutureBuilder<List<Debt>>(
      future: _future,
      builder: (context, snapshot) {
        print('--------------------------------');
        print('DebtList FutureBuilder');
        print('State : ${snapshot.connectionState}');
        print('HasData : ${snapshot.hasData}');
        print('HasError : ${snapshot.hasError}');
        print('Error : ${snapshot.error}');
        print('Items : ${snapshot.data?.length}');
        print('--------------------------------');

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Failed to load debts.\n\n${snapshot.error}',
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          );
        }

        final debts = snapshot.data ?? [];

        if (debts.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 56,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No debts recorded yet.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics:
              const NeverScrollableScrollPhysics(),
          itemCount: debts.length,
          separatorBuilder: (_, __) =>
              const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final debt = debts[index];

            return DebtCard(
              debt: debt,
              onTap: () {
                widget.onDebtTap?.call(debt);
              },
            );
          },
        );
      },
    );
  }
}