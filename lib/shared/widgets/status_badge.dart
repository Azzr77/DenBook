import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final bool active;

  const StatusBadge({
    super.key,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = active
        ? Colors.green.shade100
        : Colors.red.shade100;

    final textColor = active
        ? Colors.green.shade800
        : Colors.red.shade800;

    final icon = active
        ? Icons.check_circle
        : Icons.cancel;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: textColor,
          ),
          const SizedBox(width: 6),
          Text(
            active ? "Active" : "Inactive",
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}