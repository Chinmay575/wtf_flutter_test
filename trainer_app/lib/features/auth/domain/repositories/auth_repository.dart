import 'package:shared/shared.dart';

abstract interface class AuthRepository {
  Future<void>        seedInitialData();
  Future<List<UserEntity>> getTrainers();
  Future<UserEntity?> getUserById(String id);
  Future<UserEntity>  createMemberProfile({required String name, required String assignedTrainerId});
  Future<void>        loginAsTrainer(String trainerId);
  String?             getCurrentUserId();
  bool                get isLoggedIn;
  Future<void>        logout();
}
