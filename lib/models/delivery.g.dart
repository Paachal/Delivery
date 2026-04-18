// lib/models/delivery.g.dart
// GENERATED CODE - Manually written Hive adapter for PoC
// In production, run: flutter pub run build_runner build

part of 'delivery.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DeliveryStatusAdapter extends TypeAdapter<DeliveryStatus> {
  @override
  final int typeId = 0;

  @override
  DeliveryStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return DeliveryStatus.pending;
      case 1:
        return DeliveryStatus.delivered;
      case 2:
        return DeliveryStatus.failed;
      default:
        return DeliveryStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, DeliveryStatus obj) {
    switch (obj) {
      case DeliveryStatus.pending:
        writer.writeByte(0);
        break;
      case DeliveryStatus.delivered:
        writer.writeByte(1);
        break;
      case DeliveryStatus.failed:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliveryStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DeliveryAdapter extends TypeAdapter<Delivery> {
  @override
  final int typeId = 1;

  @override
  Delivery read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Delivery(
      id: fields[0] as String,
      storeName: fields[1] as String,
      address: fields[2] as String,
      status: fields[3] as DeliveryStatus,
      failReason: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Delivery obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.storeName)
      ..writeByte(2)
      ..write(obj.address)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.failReason);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliveryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
