// lib/providers/delivery_provider.dart
// Provider-based state management for the deliveries list.
// Exposes deliveries and methods to update status, notifying listeners.

import 'package:flutter/foundation.dart';
import '/models/delivery.dart';
import '/services/database_service.dart';

class DeliveryProvider extends ChangeNotifier {
  // Internal list of deliveries (source of truth)
  List<Delivery> _deliveries = [];

  List<Delivery> get deliveries => List.unmodifiable(_deliveries);

  /// Load all deliveries from Hive into memory
  void loadDeliveries() {
    _deliveries = DatabaseService.getAllDeliveries();
    notifyListeners();
  }

  /// Find a single delivery by ID
  Delivery? getDeliveryById(String id) {
    try {
      return _deliveries.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Mark delivery as Delivered and persist
  Future<void> markDelivered(String deliveryId) async {
    await DatabaseService.updateDeliveryStatus(
      deliveryId,
      DeliveryStatus.delivered,
    );
    loadDeliveries(); // Reload from Hive to keep state in sync
  }

  /// Mark delivery as Failed with optional reason and persist
  Future<void> markFailed(String deliveryId, {String? reason}) async {
    await DatabaseService.updateDeliveryStatus(
      deliveryId,
      DeliveryStatus.failed,
      failReason: reason,
    );
    loadDeliveries();
  }
}
