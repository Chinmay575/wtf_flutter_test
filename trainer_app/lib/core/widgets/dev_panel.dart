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
      onPressed: () {
        final ctx = navigatorKey?.currentContext ?? context;
        showModalBottomSheet(
          context: ctx,
          isScrollControlled: true,
          backgroundColor: Colors.black,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
          builder: (_) => const _DevPanelSheet(),
        );
      },
      child: const Icon(Icons.more_vert, color: Colors.white, size: 18),
    );
  }
}

class _DevPanelSheet extends StatefulWidget {
  const _DevPanelSheet();

  @override
  State<_DevPanelSheet> createState() => _DevPanelSheetState();
}

class _DevPanelSheetState extends State<_DevPanelSheet> {
  PackageInfo? _info;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((i) { if (mounted) setState(() => _info = i); });
  }

  String _mask(String? v) {
    if (v == null || v.isEmpty) return '(not set)';
    return '${v.substring(0, v.length.clamp(0, 6))}***';
  }

  @override
  Widget build(BuildContext context) {
    final entries = logger.entries;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (_, ctrl) => SingleChildScrollView(
        controller: ctrl,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[700], borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: AppSpacing.md),
              const Text('Dev Panel', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.md),
              const Text('Build Info', style: TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w600)),
              if (_info != null) ...[
                _row('App', _info!.appName),
                _row('Version', '${_info!.version}+${_info!.buildNumber}'),
              ],
              const SizedBox(height: AppSpacing.md),
              const Text('Env Vars', style: TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w600)),
              ...['HMS_ACCESS_KEY', 'HMS_SECRET', 'TOKEN_SERVER_URL'].map(
                (k) => _row(k, _mask(dotenv.maybeGet(k))),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Logs (last 20)', style: TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w600)),
                  GestureDetector(
                    onTap: () => Clipboard.setData(ClipboardData(text: entries.map((e) => e.toString()).join('\n'))),
                    child: const Text('Copy all', style: TextStyle(color: Colors.blue, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              if (entries.isEmpty)
                const Text('No logs.', style: TextStyle(color: Colors.grey, fontSize: 12))
              else
                ...entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(e.toString(), style: TextStyle(color: _tagColor(e.tag), fontSize: 11, fontFamily: 'monospace')),
                )),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(children: [
      Text('$k: ', style: const TextStyle(color: Colors.grey, fontSize: 12, fontFamily: 'monospace')),
      Expanded(child: Text(v, style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'monospace'))),
    ]),
  );

  Color _tagColor(LogTag t) => switch (t) {
    LogTag.chat => Colors.blue,
    LogTag.rtc => Colors.orange,
    LogTag.schedule => Colors.green,
    LogTag.auth => Colors.purple,
    _ => Colors.grey,
  };
}
