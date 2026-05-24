import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';
import 'package:shared/shared.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/error_snackbar.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../call/domain/repositories/call_repository.dart';
import '../../../sessions/domain/repositories/session_repository.dart';

class PreJoinScreen extends StatefulWidget {
  final String requestId;
  final CallRepository callRepo;
  final AuthRepository authRepo;
  final SessionRepository sessionRepo;

  const PreJoinScreen({
    super.key,
    required this.requestId,
    required this.callRepo,
    required this.authRepo,
    required this.sessionRepo,
  });

  @override
  State<PreJoinScreen> createState() => _PreJoinScreenState();
}

class _PreJoinScreenState extends State<PreJoinScreen> {
  bool _micEnabled = true;
  bool _camEnabled = true;
  bool _loading = true;
  CallRequestEntity? _request;
  RoomMetaEntity?   _roomMeta;
  UserEntity?       _currentUser;
  DateTime?         _callStartTime;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final uid  = widget.authRepo.getCurrentUserId()!;
      final user = await widget.authRepo.getUserById(uid);
      final reqs = await widget.callRepo.memberRequestsStream(uid).first;
      final req  = reqs.firstWhere((r) => r.id == widget.requestId,
          orElse: () => throw Exception('Request not found'));
      RoomMetaEntity? meta;
      if (req.roomMetaId != null) meta = await widget.callRepo.getRoomMeta(req.roomMetaId!);
      if (mounted) {
        setState(() {
        _request = req; _roomMeta = meta; _currentUser = user; _loading = false;
      });
      }
    } catch (e) {
      if (mounted) {
        ErrorSnackbar.show(context, 'Failed to load call info', technical: e.toString());
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _join() async {
    if (_roomMeta == null || _currentUser == null) return;
    _callStartTime = DateTime.now();
    final rtcSdk = dotenv.get('RTC_SDK', fallback: 'jitsi');
    if (rtcSdk == 'jitsi') {
      await _joinJitsi();
      return;
    }
    setState(() => _loading = true);
    try {
      final token = await widget.callRepo.getHmsToken(
        userId: _currentUser!.id,
        role: _roomMeta!.hmsRoleMember,
        roomId: _roomMeta!.hmsRoomId,
      );
      if (mounted) {
        context.go(AppRoutes.inCallPath(_roomMeta!.hmsRoomId), extra: {
          'token': token,
          'userName': _currentUser!.name,
          'role': _roomMeta!.hmsRoleMember,
          'callRequestId': widget.requestId,
        });
      }
    } catch (e) {
      if (mounted) {
        ErrorSnackbar.show(context, 'Failed to get token', technical: e.toString());
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _joinJitsi() async {
    final jitsi = JitsiMeet();
    final options = JitsiMeetConferenceOptions(
      serverURL: 'https://meet.jit.si',
      room: _roomMeta!.hmsRoomId,
      userInfo: JitsiMeetUserInfo(displayName: _currentUser!.name),
      featureFlags: {'pip.enabled': false, 'invite.enabled': false},
    );
    logger.rtc('Joining Jitsi room: ${_roomMeta!.hmsRoomId} as ${_currentUser!.name}');
    await jitsi.join(
      options,
      JitsiMeetEventListener(
        conferenceTerminated: (url, error) => _writeJitsiSessionLog(DateTime.now()),
      ),
    );
  }

  Future<void> _writeJitsiSessionLog(DateTime endTime) async {
    if (_request == null || _callStartTime == null) return;
    try {
      final log = await widget.sessionRepo.createSession(
        memberId: _request!.memberId,
        trainerId: _request!.trainerId,
        startedAt: _callStartTime!,
        endedAt: endTime,
        callRequestId: widget.requestId,
      );
      logger.rtc('Session log created: ${log.id}');
    } catch (e) {
      logger.rtc('Session log write failed: $e');
    }
    if (mounted) {
      ErrorSnackbar.showSuccess(context, 'Session saved to your logs.');
      context.go(AppRoutes.sessions);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.myRequests)),
        title: const Text('Ready to join?'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_request != null) ...[
                    Row(children: [
                      const Icon(Icons.calendar_today, size: 14, color: AppColors.grey600),
                      const SizedBox(width: AppSpacing.xs),
                      Text(DateFormat('EEE, MMM d • HH:mm').format(_request!.scheduledFor),
                          style: AppTextStyles.bodySmall),
                    ]),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(AppSpacing.md)),
                      child: _camEnabled
                          ? const Center(child: Icon(Icons.person, color: Colors.white24, size: 80))
                          : const Center(
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Icon(Icons.videocam_off, color: Colors.white54, size: 48),
                                SizedBox(height: AppSpacing.sm),
                                Text('Camera off', style: TextStyle(color: Colors.white54)),
                              ])),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(AppStrings.joinPrompt, style: AppTextStyles.body),
                  const SizedBox(height: AppSpacing.md),
                  Row(children: [
                    Expanded(child: _DeviceToggle(
                        icon: _micEnabled ? Icons.mic : Icons.mic_off,
                        label: _micEnabled ? 'Mic On' : 'Mic Off',
                        active: _micEnabled,
                        onTap: () => setState(() => _micEnabled = !_micEnabled))),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: _DeviceToggle(
                        icon: _camEnabled ? Icons.videocam : Icons.videocam_off,
                        label: _camEnabled ? 'Cam On' : 'Cam Off',
                        active: _camEnabled,
                        onTap: () => setState(() => _camEnabled = !_camEnabled))),
                  ]),
                  const SizedBox(height: AppSpacing.lg),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.video_call),
                    label: const Text('Join Call'),
                    onPressed: _roomMeta != null ? _join : null,
                  ),
                ],
              ),
            ),
    );
  }
}

class _DeviceToggle extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _DeviceToggle({required this.icon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: active ? AppColors.primary.withValues(alpha: 0.1) : AppColors.grey100,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        border: Border.all(color: active ? AppColors.primary : AppColors.grey200),
      ),
      child: Column(children: [
        Icon(icon, color: active ? AppColors.primary : AppColors.grey400, size: 28),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12,
            color: active ? AppColors.primary : AppColors.grey400,
            fontWeight: FontWeight.w500)),
      ]),
    ),
  );
}
