// lib/screens/dashboard_screen.dart
// Main delivery list screen. Shows all today's deliveries with status and route count.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/models/delivery.dart';
import '/providers/delivery_provider.dart';
import '/services/app_theme.dart';
import '/widgets/delivery_card.dart';
import 'order_details_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load deliveries when screen first mounts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeliveryProvider>().loadDeliveries();
    });
  }

  /// Build summary stat chips at the top of dashboard
  Widget _buildSummaryBar(List<Delivery> deliveries) {
    final pending =
        deliveries.where((d) => d.status == DeliveryStatus.pending).length;
    final done =
        deliveries.where((d) => d.status == DeliveryStatus.delivered).length;
    final failed =
        deliveries.where((d) => d.status == DeliveryStatus.failed).length;

    return Container(
      color: AppTheme.primaryBlue,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Row(
        children: [
          _statChip('${deliveries.length}', 'Total', Colors.white),
          const SizedBox(width: 10),
          _statChip('$pending', 'Pending', AppTheme.pendingColor),
          const SizedBox(width: 10),
          _statChip('$done', 'Done', AppTheme.deliveredColor),
          const SizedBox(width: 10),
          _statChip('$failed', 'Failed', AppTheme.failedColor),
        ],
      ),
    );
  }

  Widget _statChip(String count, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.5), width: 1),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Logout with confirmation
  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('End Shift?'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.failedColor),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Today\'s Route'),
            Text(
              'Polar Scoop Deliveries',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'End Shift',
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: Consumer<DeliveryProvider>(
        builder: (context, provider, _) {
          final deliveries = provider.deliveries;

          if (deliveries.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_rounded, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'No deliveries for today',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Summary bar stays pinned at top
              _buildSummaryBar(deliveries),

              // Delivery cards list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 12, bottom: 24),
                  itemCount: deliveries.length,
                  itemBuilder: (context, index) {
                    final delivery = deliveries[index];
                    return DeliveryCard(
                      delivery: delivery,
                      index: index,
                      onTap: () async {
                        // Navigate to detail screen and reload on return
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderDetailsScreen(
                              deliveryId: delivery.id,
                            ),
                          ),
                        );
                        // Refresh list when we come back (status may have changed)
                        if (mounted) {
                          provider.loadDeliveries();
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
