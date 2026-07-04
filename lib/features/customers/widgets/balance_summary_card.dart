import 'package:flutter/material.dart';

import '../../../models/customer.dart';
import '../../../shared/utils/currency_formatter.dart';

class BalanceSummaryCard extends StatelessWidget {
  final Customer customer;

  const BalanceSummaryCard({
    super.key,
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    final balance = customer.balance;
    final creditLimit = customer.creditLimit;
    final availableCredit = creditLimit - balance;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Balance Summary',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: _SummaryTile(
                    title: 'Outstanding Balance',
                    value: CurrencyFormatter.format(balance),
                    color: balance > 0
                        ? Colors.red
                        : Colors.green,
                    icon: Icons.account_balance_wallet,
                  ),
                ),

                const SizedBox(width: 20),

                Expanded(
                  child: _SummaryTile(
                    title: 'Credit Limit',
                    value: CurrencyFormatter.format(creditLimit),
                    color: Colors.blue,
                    icon: Icons.credit_card,
                  ),
                ),

                const SizedBox(width: 20),

                Expanded(
                  child: _SummaryTile(
                    title: 'Available Credit',
                    value: CurrencyFormatter.format(
                      availableCredit,
                    ),
                    color: availableCredit >= 0
                        ? Colors.green
                        : Colors.red,
                    icon: Icons.savings,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryTile({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 34,
          ),

          const SizedBox(height: 12),

          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}