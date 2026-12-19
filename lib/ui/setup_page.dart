import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:waymock/providers/app_state.dart';
import 'package:waymock/services/mock_service_client.dart';
import 'package:waymock/ui/theme.dart';

/// Guided, step-by-step device setup.
///
/// Android only accepts simulated fixes from the app chosen under Developer
/// options, which itself is hidden until the user taps Build number seven
/// times. Each step detects its own state, opens the exact system screen
/// that fixes it, and re-checks automatically when the user comes back.
class SetupPage extends StatefulWidget {
  const SetupPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SetupPage()),
    );
  }

  @override
  State<SetupPage> createState() => _SetupPageState();
}

enum _Step { developerOptions, mockApp, location, notifications, battery }

class _SetupPageState extends State<SetupPage> with WidgetsBindingObserver {
  final _client = MockServiceClient();

  SetupState? _device;
  bool? _location;
  bool? _notifications;
  bool? _battery;

  /// Steps that were incomplete at the last check, so a step turning green
  /// while the user was in Settings can be announced.
  Set<_Step> _pending = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh(initial: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh({bool initial = false}) async {
    final appState = context.read<AppState>();
    final results = await Future.wait<Object?>([
      _client.getSetupState(),
      Permission.location.isGranted,
      Permission.notification.isGranted,
      Permission.ignoreBatteryOptimizations.isGranted,
      appState.refreshMockLocationCheck(),
    ]);
    if (!mounted) return;
    setState(() {
      _device = results[0] as SetupState;
      _location = results[1] as bool;
      _notifications = results[2] as bool;
      _battery = results[3] as bool;
    });

    final nowPending = _Step.values.where((s) => _done(s) != true).toSet();
    final finished = _pending.difference(nowPending);
    _pending = nowPending;
    if (initial || finished.isEmpty) return;

    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(_requiredDone
          ? 'All set. Waymock is ready to mock.'
          : '${_title(finished.first)}: done'),
    ));
  }

  bool? _done(_Step step) {
    switch (step) {
      case _Step.developerOptions:
        // Selecting a mock app is only possible with Developer options on,
        // so a selected app proves it even if the flag can't be read.
        if (context.read<AppState>().isMockLocationApp == true) return true;
        return _device?.developerOptions;
      case _Step.mockApp:
        return context.read<AppState>().isMockLocationApp;
      case _Step.location:
        return _location;
      case _Step.notifications:
        return _notifications;
      case _Step.battery:
        return _battery;
    }
  }

  bool get _requiredDone =>
      _done(_Step.developerOptions) == true && _done(_Step.mockApp) == true;

  /// The first step still to do; steps after it are shown but not pushed.
  _Step? get _current {
    for (final step in _Step.values) {
      if (_done(step) != true) return step;
    }
    return null;
  }

  String _title(_Step step) => switch (step) {
        _Step.developerOptions => 'Turn on Developer options',
        _Step.mockApp => 'Select Waymock as mock location app',
        _Step.location => 'Allow location',
        _Step.notifications => 'Allow notifications',
        _Step.battery => 'Run without battery limits',
      };

  Future<void> _requestPermission(Permission permission) async {
    final status = await permission.request();
    if (status.isPermanentlyDenied) await openAppSettings();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when the mock-app check in AppState changes.
    context.select<AppState, bool?>((s) => s.isMockLocationApp);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final loading = _device == null;
    final doneCount =
        _Step.values.where((s) => _done(s) == true).length;
    final current = _current;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set up Waymock'),
        actions: [
          IconButton(
            tooltip: 'Check again',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                Text(
                  _requiredDone
                      ? 'Waymock can simulate locations on this device.'
                      : 'Android only accepts simulated locations from one '
                          'app, chosen in Developer options. Follow the '
                          'steps below. Each one checks itself when you '
                          'come back.',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: doneCount / _Step.values.length),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$doneCount of ${_Step.values.length} done',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                _StepCard(
                  number: 1,
                  title: _title(_Step.developerOptions),
                  done: _done(_Step.developerOptions),
                  active: current == _Step.developerOptions,
                  summary: 'A hidden Android menu that unlocks the mock '
                      'location setting.',
                  instructions: [
                    'Tap Open About phone below.',
                    _device!.buildNumberHint,
                    'Tap it 7 times. Enter your PIN if asked.',
                    'When you see "You are now a developer", come back here.',
                  ],
                  actionLabel: 'Open About phone',
                  actionIcon: Icons.info_outline,
                  onAction: _client.openAboutPhone,
                ),
                _StepCard(
                  number: 2,
                  title: _title(_Step.mockApp),
                  done: _done(_Step.mockApp),
                  active: current == _Step.mockApp,
                  locked: _done(_Step.developerOptions) != true,
                  summary: 'Lets Waymock replace the GPS position other apps '
                      'see.',
                  instructions: const [
                    'Tap Open Developer options below.',
                    'Scroll down to the Debugging section.',
                    'Tap Select mock location app.',
                    'Choose Waymock, then come back here.',
                  ],
                  actionLabel: 'Open Developer options',
                  actionIcon: Icons.developer_mode,
                  onAction: _client.openDeveloperSettings,
                ),
                _StepCard(
                  number: 3,
                  title: _title(_Step.location),
                  done: _done(_Step.location),
                  active: current == _Step.location,
                  summary: 'Starts the map at your real position.',
                  actionLabel: 'Allow',
                  onAction: () => _requestPermission(Permission.location),
                ),
                _StepCard(
                  number: 4,
                  title: _title(_Step.notifications),
                  done: _done(_Step.notifications),
                  active: current == _Step.notifications,
                  summary: 'Shows mocking status and alerts you if Android '
                      'rejects a mock.',
                  actionLabel: 'Allow',
                  onAction: () => _requestPermission(Permission.notification),
                ),
                _StepCard(
                  number: 5,
                  title: _title(_Step.battery),
                  done: _done(_Step.battery),
                  active: current == _Step.battery,
                  optional: true,
                  summary: 'Keeps long route simulations running with the '
                      'screen off.',
                  actionLabel: 'Allow',
                  onAction: () => _requestPermission(
                    Permission.ignoreBatteryOptimizations,
                  ),
                ),
                const SizedBox(height: 8),
                if (_requiredDone)
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.check),
                    label: const Text('Done'),
                  ),
              ],
            ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.number,
    required this.title,
    required this.done,
    required this.active,
    required this.summary,
    required this.actionLabel,
    required this.onAction,
    this.instructions = const [],
    this.actionIcon,
    this.locked = false,
    this.optional = false,
  });

  final int number;
  final String title;
  final bool? done;
  final bool active;
  final bool locked;
  final bool optional;
  final String summary;
  final List<String> instructions;
  final String actionLabel;
  final IconData? actionIcon;
  final FutureOr<void> Function() onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = theme.status;
    final isDone = done == true;
    final expanded = active && !isDone;

    final badge = AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: isDone
          ? CircleAvatar(
              key: const ValueKey('done'),
              radius: 16,
              backgroundColor: status.live,
              child: Icon(Icons.check, size: 18, color: status.onLive),
            )
          : CircleAvatar(
              key: const ValueKey('todo'),
              radius: 16,
              backgroundColor:
                  expanded ? scheme.primary : scheme.surfaceContainerHighest,
              child: Text(
                '$number',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: expanded ? scheme.onPrimary : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
    );

    return Semantics(
      container: true,
      label: '$title, ${isDone ? 'done' : locked ? 'complete the step above first' : 'to do'}',
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        color: expanded
            ? scheme.primaryContainer.withValues(alpha: 0.35)
            : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: expanded ? scheme.primary : scheme.outlineVariant,
            width: expanded ? 1.5 : 1,
          ),
        ),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    badge,
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: locked ? scheme.onSurfaceVariant : null,
                        ),
                      ),
                    ),
                    if (optional && !isDone)
                      Text(
                        'Optional',
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 44, top: 4),
                  child: Text(
                    summary,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                if (expanded && instructions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (var i = 0; i < instructions.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(left: 44, bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 22,
                            child: Text(
                              '${i + 1}.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              instructions[i],
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                if (!isDone && !locked) ...[
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(left: 44),
                    child: expanded
                        ? FilledButton.icon(
                            onPressed: onAction,
                            icon: Icon(actionIcon ?? Icons.check_circle_outline),
                            label: Text(actionLabel),
                          )
                        : FilledButton.tonal(
                            onPressed: onAction,
                            child: Text(actionLabel),
                          ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
