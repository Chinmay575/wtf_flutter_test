// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_request_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CallRequestModelAdapter extends TypeAdapter<CallRequestModel> {
  @override
  final int typeId = 2;

  @override
  CallRequestModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CallRequestModel(
      id: fields[0] as String,
      memberId: fields[1] as String,
      trainerId: fields[2] as String,
      requestedAt: fields[3] as DateTime,
      scheduledFor: fields[4] as DateTime,
      note: fields[5] as String,
      statusStr: fields[6] as String,
      declineReason: fields[7] as String?,
      roomMetaId: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CallRequestModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.memberId)
      ..writeByte(2)
      ..write(obj.trainerId)
      ..writeByte(3)
      ..write(obj.requestedAt)
      ..writeByte(4)
      ..write(obj.scheduledFor)
      ..writeByte(5)
      ..write(obj.note)
      ..writeByte(6)
      ..write(obj.statusStr)
      ..writeByte(7)
      ..write(obj.declineReason)
      ..writeByte(8)
      ..write(obj.roomMetaId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallRequestModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
