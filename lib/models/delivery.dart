// lib/models/delivery.dart
// Hive model for a single delivery entry

import 'package:hive/hive.dart';

part 'delivery.g.dart';

/// Delivery status enum
@HiveType(typeId: 0)
enum DeliveryStatus {
  @HiveField(0)
  pending,

  @HiveField(1)
  delivered,

  @HiveField(2)
  failed,
}

/// Extension to get display label and color info per status
extension DeliveryStatusExtension on DeliveryStatus {
  String get label {
    switch (this) {
      case DeliveryStatus.pending:
        return 'Pending';
      case DeliveryStatus.delivered:
        return 'Delivered';
      case DeliveryStatus.failed:
        return 'Failed';
    }
  }
}

/// Core Delivery model stored in Hive
@HiveType(typeId: 1)
class Delivery extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String storeName;

  @HiveField(2)
  final String address;

  @HiveField(3)
  DeliveryStatus status;

  @HiveField(4)
  String? failReason; // Optional reason when delivery fails

  Delivery({
    required this.id,
    required this.storeName,
    required this.address,
    this.status = DeliveryStatus.pending,
    this.failReason,
  });
}
