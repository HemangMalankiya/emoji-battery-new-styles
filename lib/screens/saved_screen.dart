import 'package:flutter/material.dart';
import '../core/localization/app_strings.dart';
import '../core/services/app_state.dart';
import '../core/theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/live_status_bar_preview.dart';

class SavedScreen extends StatelessWidget {
  final AppState state;
  const SavedScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final s = AppStrings.of(context, state.languageCode);
        final looks = state.savedLooks;

        return Scaffold(
          appBar: AppBar(title: Text(s.tr('saved_looks'))),
          body: looks.isEmpty
              ? EmptyStateView(
                  icon: Icons.bookmark_border_rounded,
                  title: s.tr('looks_empty'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppTokens.s16),
                  itemCount: looks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppTokens.s12),
                  itemBuilder: (context, i) {
                    final look = looks[i];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(look.name, style: Theme.of(context).textTheme.titleMedium),
                                ),
                                IconButton(
                                  tooltip: s.tr('delete'),
                                  onPressed: () async {
                                    final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: Text('${s.tr('delete')} "${look.name}"?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.of(ctx).pop(false),
                                            child: Text(s.tr('cancel')),
                                          ),
                                          FilledButton(
                                            onPressed: () => Navigator.of(ctx).pop(true),
                                            child: Text(s.tr('delete')),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (ok == true) {
                                      await state.deleteLook(look.id);
                                    }
                                  },
                                  icon: const Icon(Icons.delete_outline_rounded),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LiveStatusBarPreview(
                              config: look.config,
                              snapshot: state.overlayStatus.snapshot,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: () async {
                                  await state.updateConfig(
                                    look.config.copyWith(enabled: state.config.enabled),
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(s.tr('applied_success'))),
                                    );
                                    Navigator.of(context).pop();
                                  }
                                },
                                child: Text(s.tr('try_look')),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
