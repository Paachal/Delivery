// lib/models/order_item.dart
// Model for individual items within a delivery order

import 'package:hive/hive.dart';

part 'order_item.g.dart';

/// A single product line in a delivery order
@HiveType(typeId: 2)
class OrderItem extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String deliveryId; // Foreign key to parent Delivery

  @HiveField(2)
  final String name; // Product name e.g. "Vanilla Tub"

  @HiveField(3)
  final int quantity;

  OrderItem({
    required this.id,
    required this.deliveryId,
    required this.name,
    required this.quantity,
  });
}
