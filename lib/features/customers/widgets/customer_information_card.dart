import 'package:flutter/material.dart';

import '../../../models/customer.dart';
import '../../../shared/widgets/status_badge.dart';

class CustomerInformationCard extends StatelessWidget {
  final Customer customer;

  const CustomerInformationCard({
    super.key,
    required this.customer,
  });

  Widget _infoTile({
    required String label,
    required String value,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 20,
              color: Colors.blueGrey,
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  child: Text(
                    customer.fullName.isNotEmpty
                        ? customer.fullName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 20),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.fullName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        customer.customerCode,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),

                StatusBadge(
                  active: customer.isActive,
                ),
              ],
            ),

            const Divider(height: 40),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _infoTile(
                    label: "Phone",
                    value: customer.phone,
                    icon: Icons.phone,
                  ),
                ),

                Expanded(
                  child: _infoTile(
                    label: "Email",
                    value: customer.email ?? "",
                    icon: Icons.email,
                  ),
                ),
              ],
            ),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _infoTile(
                    label: "ID Number",
                    value: customer.idNumber ?? "",
                    icon: Icons.badge,
                  ),
                ),

                Expanded(
                  child: _infoTile(
                    label: "Address",
                    value: customer.address ?? "",
                    icon: Icons.location_on,
                  ),
                ),
              ],
            ),

            _infoTile(
              label: "Notes",
              value: customer.notes ?? "",
              icon: Icons.notes,
            ),
          ],
        ),
      ),
    );
  }
}