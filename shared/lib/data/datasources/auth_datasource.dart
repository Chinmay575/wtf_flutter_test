import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/user_entity.dart';
import '../models/user_model.dart';
import '../../utils/app_logger.dart';

class AuthDatasource {
  final FirebaseFirestore db;
  final _uuid = const Uuid();

  const AuthDatasource({required this.db});

  static const _col = 'users';
  static const _currentUserKey = 'currentUserId';

  Future<void> seedInitialData() async {
    logger.auth('Seeding trainer + member data');
    const trainerId = 'trainer_aarav_001';
    const memberId  = 'member_dk_001';
    final batch = db.batch();

    final trainerSnap = await db.collection(_col).doc(trainerId).get();
    if (!trainerSnap.exists) {
      batch.set(db.collection(_col).doc(trainerId),
          UserModel(id: trainerId, roleStr: 'trainer', name: 'Aarav',
              email: 'aarav@wtfgyms.com').toFirestore());
    }
    final memberSnap = await db.collection(_col).doc(memberId).get();
    if (!memberSnap.exists) {
      batch.set(db.collection(_col).doc(memberId),
          UserModel(id: memberId, roleStr: 'member', name: 'DK',
              email: 'dk@wtfgyms.com',
              assignedTrainerId: trainerId).toFirestore());
    }
    await batch.commit();
    logger.auth('Seeding complete');
  }

  Future<List<UserEntity>> getTrainers() async {
    final snap = await db.collection(_col).where('role', isEqualTo: 'trainer').get();
    return snap.docs.map((d) => UserModel.fromFirestore(d.data())).toList();
  }

  Future<UserEntity?> getUserById(String id) async {
    final doc = await db.collection(_col).doc(id).get();
    return doc.exists ? UserModel.fromFirestore(doc.data()!) : null;
  }

  Future<UserEntity> createMemberProfile({
    required String name,
    required String assignedTrainerId,
  }) async {
    final id = 'member_${_uuid.v4()}';
    final model = UserModel(
      id: id, roleStr: 'member',
      name: name,
      email: '${name.toLowerCase().replaceAll(' ', '_')}@wtfgyms.com',
      assignedTrainerId: assignedTrainerId,
    );
    await db.collection(_col).doc(id).set(model.toFirestore());
    await Hive.box<String>('auth').put(_currentUserKey, id);
    logger.auth('Member created: $name ($id)');
    return model;
  }

  Future<void> loginAsTrainer(String trainerId) async {
    await Hive.box<String>('auth').put(_currentUserKey, trainerId);
    logger.auth('Trainer logged in: $trainerId');
  }

  String? getCurrentUserId() =>
      Hive.box<String>('auth').get(_currentUserKey);

  bool get isLoggedIn => getCurrentUserId() != null;

  Future<void> logout() async {
    await Hive.box<String>('auth').delete(_currentUserKey);
    logger.auth('Logged out');
  }
}
