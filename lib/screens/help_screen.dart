import 'package:flutter/material.dart';
import '../core/localization/app_strings.dart';
import '../core/services/app_state.dart';
import '../core/services/overlay_bridge.dart';
import '../core/theme/app_theme.dart';

class HelpScreen extends StatelessWidget {
  final AppState state;
  const HelpScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context, state.languageCode);
    final theme = Theme.of(context);
    final faqs = [
      (s.tr('faq_q1'), s.tr('faq_a1')),
      (s.tr('faq_q2'), s.tr('faq_a2')),
      (s.tr('faq_q3'), s.tr('faq_a3')),
      (s.tr('faq_q4'), s.tr('faq_a4')),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(s.tr('help_faq'))),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.s16),
        children: [
          for (final faq in faqs) ...[
            Card(
              child: ExpansionTile(
                shape: const Border(),
                title: Text(faq.$1, style: theme.textTheme.titleMedium),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(faq.$2, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.tr('oem_guide_title'), style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(s.tr('oem_guide_body'), style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: OverlayBridge.openAppInfo,
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: const Text('Open App info'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
