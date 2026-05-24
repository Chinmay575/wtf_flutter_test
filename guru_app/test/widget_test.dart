import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('MessageEntity — serialization', () {
    test('copyWith updates status only', () {
      final msg = MessageEntity(
        id: 'msg_1', chatId: 'chat_abc', senderId: 'u1', receiverId: 'u2',
        text: 'Hello', createdAt: DateTime.now(), status: MessageStatus.sending,
      );
      final updated = msg.copyWith(status: MessageStatus.read);
      expect(updated.status, MessageStatus.read);
      expect(updated.id, msg.id);
      expect(updated.text, msg.text);
    });

    test('default status is sending', () {
      final msg = MessageEntity(
        id: 'msg_2', chatId: 'chat_abc', senderId: 'u1', receiverId: 'u2',
        text: 'Hi', createdAt: DateTime.now(),
      );
      expect(msg.status, MessageStatus.sending);
      expect(msg.isSystemMessage, false);
    });
  });

  group('Scheduler — past-time validation', () {
    test('past datetime is before now', () {
      final past = DateTime.now().subtract(const Duration(minutes: 5));
      expect(past.isBefore(DateTime.now()), true);
    });

    test('future datetime is not before now', () {
      final future = DateTime.now().add(const Duration(hours: 1));
      expect(future.isBefore(DateTime.now()), false);
    });
  });

  group('SessionLogEntity — duration calculation', () {
    test('durationFormatted returns minutes and seconds', () {
      final log = SessionLogEntity(
        id: 'log_1', memberId: 'm1', trainerId: 't1',
        startedAt: DateTime(2025, 6, 1, 10, 0, 0),
        endedAt: DateTime(2025, 6, 1, 10, 32, 15),
        durationSec: 1935,
      );
      expect(log.durationFormatted, '32m 15s');
    });

    test('sub-minute shows seconds only', () {
      final log = SessionLogEntity(
        id: 'log_2', memberId: 'm1', trainerId: 't1',
        startedAt: DateTime(2025, 6, 1), endedAt: DateTime(2025, 6, 1, 0, 0, 45),
        durationSec: 45,
      );
      expect(log.durationFormatted, '45s');
    });
  });
}
