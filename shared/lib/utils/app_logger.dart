import 'package:flutter/foundation.dart';

enum LogTag { chat, rtc, schedule, auth, general }

class LogEntry {
  final LogTag tag;
  final String message;
  final DateTime timestamp;

  const LogEntry({
    required this.tag,
    required this.message,
    required this.timestamp,
  });

  String get tagLabel => '[${tag.name.toUpperCase()}]';

  @override
  String toString() => '${timestamp.toIso8601String()} $tagLabel $message';
}

class AppLogger {
  AppLogger._();
  static final AppLogger instance = AppLogger._();

  final List<LogEntry> _entries = [];
  static const int _maxEntries = 20;

  List<LogEntry> get entries => List.unmodifiable(_entries);

  void log(LogTag tag, String message) {
    final entry = LogEntry(
      tag: tag,
      message: message,
      timestamp: DateTime.now(),
    );
    _entries.insert(0, entry);
    if (_entries.length > _maxEntries) {
      _entries.removeLast();
    }
    debugPrint('${entry.tagLabel} $message');
  }

  void chat(String msg) => log(LogTag.chat, msg);
  void rtc(String msg) => log(LogTag.rtc, msg);
  void schedule(String msg) => log(LogTag.schedule, msg);
  void auth(String msg) => log(LogTag.auth, msg);

  void clear() => _entries.clear();
}

final logger = AppLogger.instance;
