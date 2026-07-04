import 'package:flutter/material.dart';

class DashboardHeader extends StatelessWidget {
  final String businessName;
  final String userName;

  const DashboardHeader({
    super.key,
    required this.businessName,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    final dayName = weekdays[now.weekday - 1];

    final date =
        '$dayName, ${now.day} ${months[now.month]} ${now.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          businessName,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Welcome back, $userName',
          style: const TextStyle(
            fontSize: 18,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          date,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}