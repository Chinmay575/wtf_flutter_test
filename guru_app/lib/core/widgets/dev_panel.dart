import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared/shared.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';

class DevPanelOverlay extends StatelessWidget {
  final Widget child;
  final GlobalKey<NavigatorState>? navigatorKey;

  const DevPanelOverlay({super.key, required this.child, this.navigatorKey});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return child;
    return Stack(
      children: [
        child,
        Positioned(
          bottom: 80,
          right: 16,
          child: _DevPanelButton(navigatorKey: navigatorKey),
        ),
      ],
    );
  }
}

class _DevPanelButton extends StatelessWidget {
  final GlobalKey<NavigatorState>? navigatorKey;

  const _DevPanelButton({this.navigatorKey});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.small(
      heroTag: 'dev_panel',
      backgroundColor: Colors.black87,
      onPressed: () => _showDevPanel(context),
      child: const Icon(Icons.more_vert, color: Colors.white, size: 18),
    );
  }

  void _showDevPanel(BuildContext context) {
    final ctx = navigatorKey?.currentContext ?? context;
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const _DevPanelSheet(),
    );
  }
}

class _DevPanelSheet extends StatefulWidget {
  const _DevPanelSheet();

  @override
  State<_DevPanelSheet> createState() => _DevPanelSheetState();
}

class _DevPanelSheetState extends State<_DevPanelSheet> {
  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _packageInfo = info);
    });
  }

  String _maskValue(String key, String? value) {
    if (value == null || value.isEmpty) return '(not set)';
    final visible = value.length > 6 ? value.substring(0, 6) : value.substring(0, value.length ~/ 2);
    return '$visible***';
  }

  @override
  Widget build(BuildContext context) {
    final entries = logger.entries;
    final envKeys = ['HMS_ACCESS_KEY', 'HMS_SECRET', 'HMS_TEMPLATE_ID', 'TOKEN_SERVER_URL'];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (_, controller) => SingleChildScrollView(
        controller: controller,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Dev Panel',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.md),

              // Build info
              const Text('Build Info', style: TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: AppSpacing.xs),
              if (_packageInfo != null) ...[
                _infoRow('App', _packageInfo!.appName),
                _infoRow('Version', '${_packageInfo!.version}+${_packageInfo!.buildNumber}'),
                _infoRow('Package', _packageInfo!.packageName),
              ],
              const SizedBox(height: AppSpacing.md),

              // Env vars (masked)
              const Text('Env Vars (masked)', style: TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: AppSpacing.xs),
              ...envKeys.map((key) {
                final val = dotenv.maybeGet(key);
                return _infoRow(key, _maskValue(key, val));
              }),
              const SizedBox(height: AppSpacing.md),

              // Recent logs
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Recent Logs (last 20)', style: TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w600)),
                  GestureDetector(
                    onTap: () {
                      final allLogs = entries.map((e) => e.toString()).join('\n');
                      Clipboard.setData(ClipboardData(text: allLogs));
                    },
                    child: const Text('Copy all', style: TextStyle(color: Colors.blue, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              if (entries.isEmpty)
                const Text('No logs yet.', style: TextStyle(color: Colors.grey, fontSize: 12))
              else
                ...entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    e.toString(),
                    style: TextStyle(
                      color: _tagColor(e.tag),
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                )),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text('$key: ', style: const TextStyle(color: Colors.grey, fontSize: 12, fontFamily: 'monospace')),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'monospace')),
          ),
        ],
      ),
    );
  }

  Color _tagColor(LogTag tag) {
    switch (tag) {
      case LogTag.chat: return Colors.blue;
      case LogTag.rtc: return Colors.orange;
      case LogTag.schedule: return Colors.green;
      case LogTag.auth: return Colors.purple;
      default: return Colors.grey;
    }
  }
}
