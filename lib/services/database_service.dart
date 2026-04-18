// lib/services/database_service.dart
// Handles all Hive database operations: init, seed, CRUD

import 'package:hive_flutter/hive_flutter.dart';
import '/models/delivery.dart';
import '/models/order_item.dart';

class DatabaseService {
  static const String _deliveriesBox = 'deliveries';
  static const String _orderItemsBox = 'order_items';
  static const String _seededKey = '__seeded__'; // Sentinel to avoid re-seeding

  /// Initialize Hive and register adapters. Call once in main().
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register type adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(DeliveryStatusAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(DeliveryAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(OrderItemAdapter());
    }

    // Open boxes
    await Hive.openBox<Delivery>(_deliveriesBox);
    await Hive.openBox<OrderItem>(_orderItemsBox);
    await Hive.openBox('meta'); // For sentinel flags

    // Seed initial data only on first launch
    await _seedIfNeeded();
  }

  // ── Boxes ──────────────────────────────────────────────────────────────────

  static Box<Delivery> get _deliveries => Hive.box<Delivery>(_deliveriesBox);
  static Box<OrderItem> get _items => Hive.box<OrderItem>(_orderItemsBox);
  static Box get _meta => Hive.box('meta');

  // ── Deliveries ─────────────────────────────────────────────────────────────

  /// Returns all deliveries as a list
  static List<Delivery> getAllDeliveries() {
    return _deliveries.values.toList();
  }

  /// Returns all order items for a given delivery ID
  static List<OrderItem> getItemsForDelivery(String deliveryId) {
    return _items.values
        .where((item) => item.deliveryId == deliveryId)
        .toList();
  }

  /// Update a delivery's status and optional fail reason, then persist
  static Future<void> updateDeliveryStatus(
    String deliveryId,
    DeliveryStatus status, {
    String? failReason,
  }) async {
    final delivery = _deliveries.get(deliveryId);
    if (delivery != null) {
      delivery.status = status;
      delivery.failReason = failReason;
      await delivery.save(); // Hive HiveObject.save() persists in-place
    }
  }

  // ── Seed Data ──────────────────────────────────────────────────────────────

  /// Prepopulate database with 5 sample deliveries and their items.
  /// Only runs once; subsequent app launches skip this.
  static Future<void> _seedIfNeeded() async {
    if (_meta.get(_seededKey) == true) return;

    final seedDeliveries = [
      Delivery(
        id: 'd1',
        storeName: 'Frosty Corner Store',
        address: '14 Polar Ave, Iceberg District',
      ),
      Delivery(
        id: 'd2',
        storeName: 'Chill & Grill Café',
        address: '88 Sundae Blvd, Scoopville',
      ),
      Delivery(
        id: 'd3',
        storeName: 'The Sweet Freezer',
        address: '3 Glacier Road, Coldbrook',
      ),
      Delivery(
        id: 'd4',
        storeName: 'Snowflake Supermart',
        address: '201 Blizzard Street, Freezeton',
      ),
      Delivery(
        id: 'd5',
        storeName: 'Arctic Bites Kiosk',
        address: '9 Tundra Lane, Frozenfield',
      ),
    ];

    // Save deliveries using their id as the Hive key
    for (final d in seedDeliveries) {
      await _deliveries.put(d.id, d);
    }

    // Seed order items per delivery
    final seedItems = [
      // Frosty Corner Store
      OrderItem(
          id: 'i1', deliveryId: 'd1', name: 'Vanilla Tub (5L)', quantity: 5),
      OrderItem(
          id: 'i2', deliveryId: 'd1', name: 'Chocolate Bar Box', quantity: 12),
      OrderItem(
          id: 'i3', deliveryId: 'd1', name: 'Strawberry Sorbet', quantity: 3),

      // Chill & Grill Café
      OrderItem(
          id: 'i4',
          deliveryId: 'd2',
          name: 'Mint Choc Chip Tub (5L)',
          quantity: 4),
      OrderItem(
          id: 'i5',
          deliveryId: 'd2',
          name: 'Cone Waffle Box (50ct)',
          quantity: 2),
      OrderItem(
          id: 'i6', deliveryId: 'd2', name: 'Mango Sorbet Pint', quantity: 8),

      // The Sweet Freezer
      OrderItem(
          id: 'i7', deliveryId: 'd3', name: 'Cookies & Cream Tub', quantity: 6),
      OrderItem(
          id: 'i8', deliveryId: 'd3', name: 'Caramel Swirl Tub', quantity: 4),
      OrderItem(
          id: 'i9',
          deliveryId: 'd3',
          name: 'Rainbow Popsicle Pack',
          quantity: 10),

      // Snowflake Supermart
      OrderItem(
          id: 'i10', deliveryId: 'd4', name: 'Vanilla Tub (10L)', quantity: 8),
      OrderItem(
          id: 'i11',
          deliveryId: 'd4',
          name: 'Neapolitan Tub (5L)',
          quantity: 5),
      OrderItem(
          id: 'i12',
          deliveryId: 'd4',
          name: 'Chocolate Fudge Bar Box',
          quantity: 20),
      OrderItem(
          id: 'i13', deliveryId: 'd4', name: 'Spoons & Cups Pack', quantity: 4),

      // Arctic Bites Kiosk
      OrderItem(
          id: 'i14', deliveryId: 'd5', name: 'Lemon Sherbet Pint', quantity: 6),
      OrderItem(
          id: 'i15', deliveryId: 'd5', name: 'Bubblegum Tub (5L)', quantity: 2),
      OrderItem(
          id: 'i16',
          deliveryId: 'd5',
          name: 'Mixed Fruit Ice Pops',
          quantity: 15),
    ];

    for (final item in seedItems) {
      await _items.put(item.id, item);
    }

    // Mark as seeded so we never run this again
    await _meta.put(_seededKey, true);
  }
}
