// lib/screens/order_details_screen.dart
// Detailed view of a single delivery with items list and action buttons.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/models/delivery.dart';
import '/providers/delivery_provider.dart';
import '/services/app_theme.dart';
import '/services/database_service.dart';
import '/widgets/status_badge.dart';

class OrderDetailsScreen extends StatelessWidget {
  final String deliveryId;

  const OrderDetailsScreen({super.key, required this.deliveryId});

  // ── Action handlers ─────────────────────────────────────────────────────

  /// Show confirmation dialog then mark as Delivered
  Future<void> _confirmDelivered(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppTheme.deliveredColor),
            SizedBox(width: 10),
            Text('Confirm Delivery'),
          ],
        ),
        content: const Text('Mark this order as successfully delivered?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.deliveredColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(100, 42),
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<DeliveryProvider>().markDelivered(deliveryId);
      Navigator.of(context).pop(); // Return to Dashboard
    }
  }

  /// Show dialog with reason input then mark as Failed
  Future<void> _confirmFailed(BuildContext context) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.cancel_rounded, color: AppTheme.failedColor),
            SizedBox(width: 10),
            Text('Report Failed Delivery'),
          ],
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Please provide a reason for the failure:'),
              const SizedBox(height: 16),
              TextFormField(
                controller: reasonController,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: 'e.g. Store was closed, access denied...',
                  hintStyle:
                      TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.all(14),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a reason'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, true);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.failedColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(100, 42),
            ),
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<DeliveryProvider>().markFailed(
            deliveryId,
            reason: reasonController.text.trim(),
          );
      Navigator.of(context).pop(); // Return to Dashboard
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryProvider>(
      builder: (context, provider, _) {
        final delivery = provider.getDeliveryById(deliveryId);
        final items = DatabaseService.getItemsForDelivery(deliveryId);

        if (delivery == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Order Details')),
            body: const Center(child: Text('Delivery not found.')),
          );
        }

        final isActionable = delivery.status == DeliveryStatus.pending;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Order Details'),
            leading: const BackButton(),
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Store header card ──────────────────────────────────────
                Container(
                  width: double.infinity,
                  color: AppTheme.primaryBlue,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(status: delivery.status),
                      const SizedBox(height: 12),
                      Text(
                        delivery.storeName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: Colors.white70,
                            size: 16,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              delivery.address,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Order items section ────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Text(
                    'Order Items (${items.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                ),

                // Items list
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No items found for this delivery.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  ...items.map(
                    (item) => Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black38,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppTheme.accentCyan.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.icecream_rounded,
                            color: AppTheme.accentCyan,
                            size: 22,
                          ),
                        ),
                        title: Text(
                          item.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'x${item.quantity}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryBlue,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // ── Fail reason (if applicable) ────────────────────────────
                if (delivery.status == DeliveryStatus.failed &&
                    delivery.failReason != null &&
                    delivery.failReason!.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.failedColor.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.failedColor.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppTheme.failedColor,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Failure Reason',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.failedColor,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                delivery.failReason!,
                                style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 32),

                // ── Action buttons ─────────────────────────────────────────
                if (isActionable)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: ElevatedButton.icon(
                      onPressed: () => _confirmDelivered(context),
                      icon: const Icon(Icons.check_circle_outline_rounded,
                          size: 22),
                      label: const Text('Mark as Delivered'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.deliveredColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 58),
                      ),
                    ),
                  ),

                if (isActionable)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    child: ElevatedButton.icon(
                      onPressed: () => _confirmFailed(context),
                      icon: const Icon(Icons.cancel_outlined, size: 22),
                      label: const Text('Mark as Failed'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.failedColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 58),
                      ),
                    ),
                  ),

                // If already completed, show a status message instead
                if (!isActionable)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppTheme.statusColor(delivery.status.label)
                            .withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.statusColor(delivery.status.label)
                              .withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            AppTheme.statusIcon(delivery.status.label),
                            color: AppTheme.statusColor(delivery.status.label),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'This delivery is ${delivery.status.label}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color:
                                  AppTheme.statusColor(delivery.status.label),
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
