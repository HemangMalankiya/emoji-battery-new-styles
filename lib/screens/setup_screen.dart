import 'package:flutter/material.dart';
import '../core/localization/app_strings.dart';
import '../core/services/app_state.dart';
import '../core/services/overlay_bridge.dart';
import '../core/theme/app_theme.dart';

class SetupScreen extends StatefulWidget {
  final AppState state;
  const SetupScreen({super.key, required this.state});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.state.refreshOverlayStatus();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.state.refreshOverlayStatus();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _promptAccessibilityDisclosure() async {
    final s = AppStrings.of(context, widget.state.languageCode);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.shield_outlined, size: 32, color: Theme.of(ctx).colorScheme.secondary),
        title: Text(s.tr('a11y_title')),
        content: Text(s.tr('a11y_disclosure')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.tr('not_now')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.tr('agree_continue')),
          ),
        ],
      ),
    );
    if (accepted == true) {
      await OverlayBridge.openAccessibilitySettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final s = AppStrings.of(context, widget.state.languageCode);
        final status = widget.state.overlayStatus;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;

        if (status.accessibilityEnabled && status.notificationEnabled && status.ignoringBatteryOptimizations) {
          return Scaffold(
            appBar: AppBar(title: Text(s.tr('setup_title'))),
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTokens.s24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(32),
                          child: Image.asset('assets/images/success_badge.jpg', width: 200, height: 200, fit: BoxFit.cover),
                        ),
                        const SizedBox(height: AppTokens.s24),
                        Text(s.tr('all_set_title'), style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
                        const SizedBox(height: AppTokens.s8),
                        Text(s.tr('all_set_desc'), style: theme.textTheme.bodyLarge, textAlign: TextAlign.center),
                        const SizedBox(height: AppTokens.s24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(s.tr('back_home')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(s.tr('setup_title')),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Skip'),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  padding: const EdgeInsets.all(AppTokens.s16),
                  children: [
                    // Friendly testing note for sideloaded APKs on Android 13–16
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(AppTokens.rCard),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline_rounded, color: scheme.secondary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Testing a sideloaded APK? You can skip permissions and still preview & customize everything inside the app. To enable the live bar on Android 13+, tap App info → ⋮ → Allow restricted settings first.',
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSecondaryContainer),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _PermissionCard(
                      icon: Icons.accessibility_new_rounded,
                      title: s.tr('a11y_title'),
                      description: s.tr('a11y_disclosure'),
                      granted: status.accessibilityEnabled,
                      grantedLabel: s.tr('allowed'),
                      actionLabel: s.tr('allow'),
                      requiredTag: true,
                      onPressed: _promptAccessibilityDisclosure,
                    ),
                    const SizedBox(height: 12),
                    _PermissionCard(
                      icon: Icons.notifications_outlined,
                      title: s.tr('notif_title'),
                      description: s.tr('notif_desc'),
                      granted: status.notificationEnabled,
                      grantedLabel: s.tr('allowed'),
                      actionLabel: s.tr('allow'),
                      onPressed: OverlayBridge.openNotificationSettings,
                    ),
                    const SizedBox(height: 12),
                    _PermissionCard(
                      icon: Icons.signal_cellular_alt_rounded,
                      title: s.tr('phone_title'),
                      description: s.tr('phone_desc'),
                      granted: status.phoneStateGranted,
                      grantedLabel: s.tr('allowed'),
                      actionLabel: s.tr('allow'),
                      onPressed: () async {
                        await OverlayBridge.requestPhoneState();
                        await widget.state.refreshOverlayStatus();
                      },
                    ),
                    const SizedBox(height: 12),
                    _PermissionCard(
                      icon: Icons.battery_saver_rounded,
                      title: s.tr('battery_opt_title'),
                      description: s.tr('battery_opt_desc'),
                      granted: status.ignoringBatteryOptimizations,
                      grantedLabel: s.tr('allowed'),
                      actionLabel: s.tr('allow'),
                      onPressed: () async {
                        final opened = await OverlayBridge.openBatteryOptimizationSettings();
                        if (!opened) {
                          await OverlayBridge.openAppInfo();
                        }
                        await Future<void>.delayed(const Duration(milliseconds: 400));
                        await widget.state.refreshOverlayStatus();
                      },
                    ),
                    const SizedBox(height: AppTokens.s16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppTokens.rCard),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.tr('oem_guide_title'), style: theme.textTheme.titleSmall),
                          const SizedBox(height: 8),
                          Text(s.tr('oem_guide_body'), style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: OverlayBridge.openAppInfo,
                                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                                label: const Text('Open App info'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Continue in preview mode'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PermissionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool granted;
  final String grantedLabel;
  final String actionLabel;
  final bool requiredTag;
  final VoidCallback onPressed;

  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.granted,
    required this.grantedLabel,
    required this.actionLabel,
    required this.onPressed,
    this.requiredTag = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: granted ? scheme.secondaryContainer : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: granted ? scheme.secondary : scheme.onSurface),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
                if (granted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(AppTokens.rPill),
                    ),
                    child: Text(
                      grantedLabel,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: scheme.secondary),
                    ),
                  )
                else if (requiredTag)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppTokens.rPill),
                    ),
                    child: Text(
                      'Required',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: scheme.primary),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(description, style: theme.textTheme.bodyMedium),
            if (!granted) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: onPressed,
                  style: FilledButton.styleFrom(minimumSize: const Size(48, 42)),
                  child: Text(actionLabel),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
