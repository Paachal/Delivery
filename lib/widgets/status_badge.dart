// lib/widgets/status_badge.dart
// Reusable pill badge showing color-coded delivery status with icon

import 'package:flutter/material.dart';
import '../models/delivery.dart';
import '../services/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final DeliveryStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final label = status.label;
    final color = AppTheme.statusColor(label);
    final icon = AppTheme.statusIcon(label);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
