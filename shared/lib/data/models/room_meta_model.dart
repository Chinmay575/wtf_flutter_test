import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/room_meta_entity.dart';

part 'room_meta_model.g.dart';

@HiveType(typeId: 4)
class RoomMetaModel extends HiveObject implements RoomMetaEntity {
  @HiveField(0) @override final String id;
  @HiveField(1) @override final String callRequestId;
  @HiveField(2) @override final String hmsRoomId;
  @HiveField(3) @override final String hmsRoleMember;
  @HiveField(4) @override final String hmsRoleTrainer;

  RoomMetaModel({
    required this.id,
    required this.callRequestId,
    required this.hmsRoomId,
    required this.hmsRoleMember,
    required this.hmsRoleTrainer,
  });

  factory RoomMetaModel.fromFirestore(Map<String, dynamic> d) => RoomMetaModel(
    id: d['id'] as String,
    callRequestId: d['callRequestId'] as String,
    hmsRoomId: d['hmsRoomId'] as String,
    hmsRoleMember: d['hmsRoleMember'] as String? ?? 'member',
    hmsRoleTrainer: d['hmsRoleTrainer'] as String? ?? 'host',
  );

  Map<String, dynamic> toFirestore() => {
    'id': id, 'callRequestId': callRequestId, 'hmsRoomId': hmsRoomId,
    'hmsRoleMember': hmsRoleMember, 'hmsRoleTrainer': hmsRoleTrainer,
  };
}
