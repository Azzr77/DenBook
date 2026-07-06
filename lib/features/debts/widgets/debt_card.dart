import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/debt.dart';
import '../../../shared/utils/currency_formatter.dart';

class DebtCard extends StatelessWidget {
  final Debt debt;
  final VoidCallback? onTap;

  const DebtCard({
    super.key,
    required this.debt,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final currency = CurrencyFormatter.format;
    final date = DateFormat('dd MMM yyyy');

    final paid = debt.balance <= 0 || debt.isPaid;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      debt.reference,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                  _StatusChip(
                    paid: paid,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                debt.description,
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),

              if (debt.notes != null &&
                  debt.notes!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  debt.notes!,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                  ),
                ),
              ],

              const Divider(height: 28),

              _InfoRow(
                title: 'Debt Date',
                value: date.format(
                  debt.debtDate,
                ),
              ),

              _InfoRow(
                title: 'Due Date',
                value: date.format(
                  debt.dueDate,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _AmountTile(
                      title: 'Amount',
                      value: currency(
                        debt.amount,
                      ),
                      color: Colors.blue,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _AmountTile(
                      title: 'Balance',
                      value: currency(
                        debt.balance,
                      ),
                      color: paid
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool paid;

  const _StatusChip({
    required this.paid,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        paid
            ? Icons.check_circle
            : Icons.schedule,
        size: 18,
        color: paid
            ? Colors.green
            : Colors.orange,
      ),
      label: Text(
        paid
            ? 'Paid'
            : 'Outstanding',
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String title;
  final String value;

  const _InfoRow({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 2,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color:
                    Colors.grey.shade600,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountTile extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _AmountTile({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.08,
        ),
        borderRadius:
            BorderRadius.circular(10),
        border: Border.all(
          color: color.withValues(
            alpha: 0.20,
          ),
        ),
      ),
      child: Column(
        children: [
          Text(title),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}