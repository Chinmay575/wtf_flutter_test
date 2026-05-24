import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('CallRequestEntity', () {
    test('isPending for pending status', () {
      final req = CallRequestEntity(
        id: 'req_1', memberId: 'm1', trainerId: 't1',
        requestedAt: DateTime.now(),
        scheduledFor: DateTime.now().add(const Duration(hours: 2)),
        note: 'Macros review',
      );
      expect(req.isPending, true);
      expect(req.isApproved, false);
      expect(req.isDeclined, false);
    });

    test('canJoinNow when approved and within 10 min', () {
      final req = CallRequestEntity(
        id: 'req_2', memberId: 'm1', trainerId: 't1',
        requestedAt: DateTime.now(),
        scheduledFor: DateTime.now().add(const Duration(minutes: 5)),
        note: '', status: CallRequestStatus.approved,
      );
      expect(req.canJoinNow, true);
    });

    test('canJoinNow false when approved but far away', () {
      final req = CallRequestEntity(
        id: 'req_3', memberId: 'm1', trainerId: 't1',
        requestedAt: DateTime.now(),
        scheduledFor: DateTime.now().add(const Duration(hours: 3)),
        note: '', status: CallRequestStatus.approved,
      );
      expect(req.canJoinNow, false);
    });
  });

  group('UserEntity — role', () {
    test('trainer role', () {
      final user = UserEntity(id: 'u1', role: UserRole.trainer, name: 'Aarav', email: 'a@wtf.com');
      expect(user.isTrainer, true);
      expect(user.isMember, false);
    });

    test('member role', () {
      final user = UserEntity(id: 'u2', role: UserRole.member, name: 'DK', email: 'dk@wtf.com');
      expect(user.isMember, true);
      expect(user.isTrainer, false);
    });
  });
}
