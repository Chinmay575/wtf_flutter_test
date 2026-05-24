import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/user_entity.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject implements UserEntity {
  @HiveField(0)
  @override
  final String id;

  @HiveField(1)
  final String roleStr;

  @HiveField(2)
  @override
  final String name;

  @HiveField(3)
  @override
  final String email;

  @HiveField(4)
  @override
  final String? avatarUrl;

  @HiveField(5)
  @override
  final String? assignedTrainerId;

  UserModel({
    required this.id,
    required this.roleStr,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.assignedTrainerId,
  });

  @override
  UserRole get role => roleStr == 'trainer' ? UserRole.trainer : UserRole.member;

  @override
  bool get isTrainer => role == UserRole.trainer;

  @override
  bool get isMember => role == UserRole.member;

  factory UserModel.fromFirestore(Map<String, dynamic> d) => UserModel(
    id: d['id'] as String,
    roleStr: d['role'] as String? ?? 'member',
    name: d['name'] as String,
    email: d['email'] as String,
    avatarUrl: d['avatarUrl'] as String?,
    assignedTrainerId: d['assignedTrainerId'] as String?,
  );

  factory UserModel.fromEntity(UserEntity e) => UserModel(
    id: e.id,
    roleStr: e.role.name,
    name: e.name,
    email: e.email,
    avatarUrl: e.avatarUrl,
    assignedTrainerId: e.assignedTrainerId,
  );

  Map<String, dynamic> toFirestore() => {
    'id': id,
    'role': roleStr,
    'name': name,
    'email': email,
    'avatarUrl': avatarUrl,
    'assignedTrainerId': assignedTrainerId,
  };
}
