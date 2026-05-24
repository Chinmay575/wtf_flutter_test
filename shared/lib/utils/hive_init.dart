import 'package:hive_flutter/hive_flutter.dart';
import '../data/models/user_model.dart';
import '../data/models/message_model.dart';
import '../data/models/call_request_model.dart';
import '../data/models/session_log_model.dart';
import '../data/models/room_meta_model.dart';

void registerHiveAdapters() {
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(UserModelAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(MessageModelAdapter());
  if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(CallRequestModelAdapter());
  if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(SessionLogModelAdapter());
  if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(RoomMetaModelAdapter());
}
