import 'package:flutter/material.dart';
import '../core/localization/app_strings.dart';
import '../core/services/app_state.dart';
import '../core/theme/app_theme.dart';
import 'main_shell.dart';

class LanguageScreen extends StatefulWidget {
  final AppState state;
  final bool isFirstRun;

  const LanguageScreen({
    super.key,
    required this.state,
    this.isFirstRun = false,
  });

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late String _selected;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = widget.state.languageCode;
  }

  Future<void> _confirm() async {
    await widget.state.selectLanguage(_selected, markSelected: true);
    if (!mounted) return;
    if (widget.isFirstRun) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => MainShell(state: widget.state)),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context, _selected);
    final theme = Theme.of(context);
    final q = _query.trim().toLowerCase();
    final filtered = AppStrings.languages.where((l) {
      if (q.isEmpty) return true;
      return l.nativeName.toLowerCase().contains(q) ||
          l.englishName.toLowerCase().contains(q) ||
          l.code.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.tr('choose_language')),
        automaticallyImplyLeading: !widget.isFirstRun,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTokens.s12),
            child: FilledButton(
              onPressed: _confirm,
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 40),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text(s.tr('continue_btn')),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppTokens.s16, AppTokens.s4, AppTokens.s16, AppTokens.s12),
                  child: Text(
                    s.tr('language_subtitle'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s16),
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: s.tr('search_language'),
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: theme.colorScheme.surface,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: theme.colorScheme.outline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: theme.colorScheme.outline),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.s12),
                Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(AppTokens.s16, 0, AppTokens.s16, AppTokens.s24),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final lang = filtered[index];
                  final selected = lang.code == _selected;
                  return Material(
                    color: selected ? theme.colorScheme.secondaryContainer : theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppTokens.rCard),
                    child: InkWell(
                      onTap: () => setState(() => _selected = lang.code),
                      borderRadius: BorderRadius.circular(AppTokens.rCard),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTokens.rCard),
                          border: Border.all(
                            color: selected ? theme.colorScheme.secondary : theme.colorScheme.outline,
                            width: selected ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selected
                                    ? theme.colorScheme.secondary
                                    : theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                lang.code.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: selected ? Colors.white : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(lang.nativeName, style: theme.textTheme.titleMedium),
                                  Text(
                                    lang.isRtl ? '${lang.englishName} · RTL' : lang.englishName,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                              color: selected ? theme.colorScheme.secondary : theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
