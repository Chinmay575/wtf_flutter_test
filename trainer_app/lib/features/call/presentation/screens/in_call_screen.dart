import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hmssdk_flutter/hmssdk_flutter.dart';
import 'package:shared/shared.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/error_snackbar.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../sessions/domain/repositories/session_repository.dart';
import '../../../sessions/presentation/screens/rate_session_sheet.dart';

class InCallScreen extends StatefulWidget {
  final String roomId;
  final String token;
  final String userName;
  final String role;
  final String? callRequestId;
  final SessionRepository sessionRepo;
  final AuthRepository authRepo;

  const InCallScreen({
    super.key,
    required this.roomId,
    required this.token,
    required this.userName,
    required this.role,
    required this.sessionRepo,
    required this.authRepo,
    this.callRequestId,
  });

  @override
  State<InCallScreen> createState() => _InCallScreenState();
}

class _InCallScreenState extends State<InCallScreen>
    implements HMSUpdateListener, HMSActionResultListener {
  late HMSSDK _hmsSDK;

  bool _isMuted = false;
  bool _isVideoOff = false;
  bool _isReconnecting = false;
  bool _isJoined = false;

  HMSPeer? _remotePeer;
  HMSVideoTrack? _localVideoTrack;
  HMSVideoTrack? _remoteVideoTrack;

  DateTime? _callStartTime;
  String? _createdSessionLogId;

  @override
  void initState() {
    super.initState();
    _callStartTime = DateTime.now();
    _initHMS();
  }

  Future<void> _initHMS() async {
    _hmsSDK = HMSSDK();
    await _hmsSDK.build();
    _hmsSDK.addUpdateListener(listener: this);

    final config = HMSConfig(
      authToken: widget.token,
      userName: widget.userName,
    );
    await _hmsSDK.join(config: config);
    logger.rtc('Joining room ${widget.roomId} as ${widget.userName} (${widget.role})');
  }

  Future<void> _endCall() async {
    logger.rtc('Ending call in room ${widget.roomId}');
    final endTime = DateTime.now();

    try {
      if (widget.role == 'host') {
        await _hmsSDK.endRoom(lock: false, reason: 'Session complete');
      } else {
        await _hmsSDK.leave();
      }
    } catch (_) {}

    await _writeSessionLog(endTime);
  }

  Future<void> _writeSessionLog(DateTime endTime) async {
    final uid = widget.authRepo.getCurrentUserId();
    if (uid == null || _callStartTime == null) return;

    try {
      final isMember = widget.role == 'member';
      final memberId  = isMember ? uid : (_remotePeer?.customerUserId ?? uid);
      final trainerId = isMember ? (_remotePeer?.customerUserId ?? uid) : uid;

      final log = await widget.sessionRepo.createSession(
        memberId: memberId,
        trainerId: trainerId,
        startedAt: _callStartTime!,
        endedAt: endTime,
        callRequestId: widget.callRequestId,
      );
      _createdSessionLogId = log.id;
      logger.rtc('Session log created: ${log.id} duration=${log.durationSec}s');
    } catch (e) {
      logger.rtc('Session log write failed: $e');
    }

    if (mounted) _showPostCallSheet();
  }

  void _showPostCallSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      isScrollControlled: true,
      builder: (_) => RateSessionSheet(
        sessionLogId: _createdSessionLogId,
        isMember: widget.role == 'member',
        onDone: () {
          Navigator.pop(context);
          if (mounted) {
            ErrorSnackbar.showSuccess(context, 'Session saved to your logs.');
            context.go(AppRoutes.sessions);
          }
        },
      ),
    );
  }

  // ── HMS Update Listener ────────────────────────────────────────────────

  @override
  void onJoin({required HMSRoom room}) {
    setState(() => _isJoined = true);
    logger.rtc('Joined room: ${room.id}');
  }

  @override
  void onPeerUpdate({required HMSPeer peer, required HMSPeerUpdate update}) {
    if (update == HMSPeerUpdate.peerJoined) {
      if (!peer.isLocal) setState(() => _remotePeer = peer);
      logger.rtc('Peer joined: ${peer.name}');
    } else if (update == HMSPeerUpdate.peerLeft) {
      if (!peer.isLocal) {
        setState(() {
          _remotePeer = null;
          _remoteVideoTrack = null;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${peer.name} has left the call')),
          );
        }
      }
    }
  }

  @override
  void onTrackUpdate({required HMSTrack track, required HMSTrackUpdate trackUpdate, required HMSPeer peer}) {
    if (track.kind == HMSTrackKind.kHMSTrackKindVideo) {
      final videoTrack = track as HMSVideoTrack;
      if (peer.isLocal) {
        setState(() => _localVideoTrack = trackUpdate == HMSTrackUpdate.trackRemoved ? null : videoTrack);
      } else {
        setState(() => _remoteVideoTrack = trackUpdate == HMSTrackUpdate.trackRemoved ? null : videoTrack);
      }
    }
    if (peer.isLocal && track.kind == HMSTrackKind.kHMSTrackKindAudio) {
      setState(() => _isMuted = track.isMute);
    }
  }

  @override
  void onReconnecting() {
    setState(() => _isReconnecting = true);
    logger.rtc('Reconnecting...');
  }

  @override
  void onReconnected() {
    setState(() => _isReconnecting = false);
    logger.rtc('Reconnected.');
  }

  @override
  void onRoomUpdate({required HMSRoom room, required HMSRoomUpdate update}) {
    logger.rtc('Room update: $update');
  }

  @override
  void onHMSError({required HMSException error}) {
    logger.rtc('HMS error: ${error.message}');
    if (mounted) ErrorSnackbar.show(context, error.message ?? 'Call error', technical: error.description);
  }

  @override
  void onRoleChangeRequest({required HMSRoleChangeRequest roleChangeRequest}) {}

  @override
  void onRemovedFromRoom({required HMSPeerRemovedFromPeer hmsPeerRemovedFromPeer}) {
    logger.rtc('Removed from room: ${hmsPeerRemovedFromPeer.reason}');
    _writeSessionLog(DateTime.now());
  }

  @override void onAudioDeviceChanged({HMSAudioDevice? currentAudioDevice, List<HMSAudioDevice>? availableAudioDevice}) {}
  @override void onChangeTrackStateRequest({required HMSTrackChangeRequest hmsTrackChangeRequest}) {}
  @override void onMessage({required HMSMessage message}) {}
  @override void onSessionStoreAvailable({HMSSessionStore? hmsSessionStore}) {}
  @override void onUpdateSpeakers({required List<HMSSpeaker> updateSpeakers}) {}
  @override void onPeerListUpdate({required List<HMSPeer> addedPeers, required List<HMSPeer> removedPeers}) {}

  // ── HMSActionResultListener ────────────────────────────────────────────
  @override
  void onSuccess({HMSActionResultListenerMethod? methodType, Map<String, dynamic>? arguments}) {}

  @override
  void onException({HMSActionResultListenerMethod? methodType, Map<String, dynamic>? arguments, required HMSException hmsException}) {
    logger.rtc('HMS action exception: ${hmsException.message}');
  }

  // ── Controls ────────────────────────────────────────────────────────────

  Future<void> _toggleMute() async {
    await _hmsSDK.toggleMicMuteState();
    setState(() => _isMuted = !_isMuted);
    logger.rtc(_isMuted ? 'Muted mic' : 'Unmuted mic');
  }

  Future<void> _toggleVideo() async {
    await _hmsSDK.toggleCameraMuteState();
    setState(() => _isVideoOff = !_isVideoOff);
    logger.rtc(_isVideoOff ? 'Video off' : 'Video on');
  }

  Future<void> _flipCamera() async {
    await _hmsSDK.switchCamera();
    logger.rtc('Camera flipped');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Remote video (full screen)
            if (_remoteVideoTrack != null)
              HMSVideoView(track: _remoteVideoTrack!)
            else
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person, color: Colors.white24, size: 80),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _isJoined ? 'Waiting for other participant...' : 'Connecting...',
                      style: const TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
              ),

            // Local video (PiP top-right)
            if (_localVideoTrack != null && !_isVideoOff)
              Positioned(
                top: AppSpacing.md,
                right: AppSpacing.md,
                width: 100,
                height: 140,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.sm),
                  child: HMSVideoView(
                    track: _localVideoTrack!,
                    scaleType: ScaleType.SCALE_ASPECT_FILL,
                  ),
                ),
              ),

            // Peer name label
            if (_remotePeer != null)
              Positioned(
                bottom: 100,
                left: AppSpacing.md,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(_remotePeer!.name, style: const TextStyle(color: Colors.white, fontSize: 13)),
                ),
              ),

            // Reconnecting overlay
            if (_isReconnecting)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: AppSpacing.md),
                      Text('Reconnecting...', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ),

            // Controls bar
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _CallButton(
                      icon: _isMuted ? Icons.mic_off : Icons.mic,
                      label: _isMuted ? 'Unmute' : 'Mute',
                      onTap: _toggleMute,
                      active: !_isMuted,
                    ),
                    _CallButton(
                      icon: _isVideoOff ? Icons.videocam_off : Icons.videocam,
                      label: _isVideoOff ? 'Video On' : 'Video Off',
                      onTap: _toggleVideo,
                      active: !_isVideoOff,
                    ),
                    _CallButton(
                      icon: Icons.flip_camera_ios,
                      label: 'Flip',
                      onTap: _flipCamera,
                      active: true,
                    ),
                    _CallButton(
                      icon: Icons.call_end,
                      label: 'End',
                      onTap: _endCall,
                      active: false,
                      color: AppColors.error,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _hmsSDK.removeUpdateListener(listener: this);
    _hmsSDK.destroy();
    super.dispose();
  }
}

class _CallButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final Color? color;

  const _CallButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.active,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final bg = color ?? (active ? Colors.white24 : Colors.white12);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: color != null ? Colors.white : (active ? Colors.white : Colors.white54), size: 24),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }
}
