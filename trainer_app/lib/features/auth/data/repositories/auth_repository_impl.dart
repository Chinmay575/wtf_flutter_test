import 'package:shared/shared.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDatasource _ds;
  const AuthRepositoryImpl(this._ds);

  @override Future<void> seedInitialData() => _ds.seedInitialData();
  @override Future<List<UserEntity>> getTrainers() => _ds.getTrainers();
  @override Future<UserEntity?> getUserById(String id) => _ds.getUserById(id);
  @override Future<UserEntity> createMemberProfile({required String name, required String assignedTrainerId}) =>
      _ds.createMemberProfile(name: name, assignedTrainerId: assignedTrainerId);
  @override Future<void> loginAsTrainer(String trainerId) => _ds.loginAsTrainer(trainerId);
  @override String? getCurrentUserId() => _ds.getCurrentUserId();
  @override bool get isLoggedIn => _ds.isLoggedIn;
  @override Future<void> logout() => _ds.logout();
}
