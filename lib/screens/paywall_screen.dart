import 'package:flutter/material.dart';
import '../core/localization/app_strings.dart';
import '../core/services/app_state.dart';
import '../core/services/billing_service.dart';
import '../core/theme/app_theme.dart';

class PaywallScreen extends StatefulWidget {
  final AppState state;
  const PaywallScreen({super.key, required this.state});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  String _selectedId = BillingService.yearlyId;
  bool _busy = false;

  Future<void> _subscribe() async {
    final plan = BillingService.plans.firstWhere((p) => p.id == _selectedId);
    setState(() => _busy = true);
    final started = await BillingService.instance.purchase(plan);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!started) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Configure Google Play product IDs & Merchant Account in Play Console to enable live payments.'),
        ),
      );
    }
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    await BillingService.instance.restorePurchases();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.state.isPro ? 'Pro restored!' : 'No active purchase found yet.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context, widget.state.languageCode);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.height < 640 || size.width < 360;
    final bannerHeight = isCompact ? 148.0 : 184.0;

    final perks = [
      (Icons.block_rounded, s.tr('pro_perk_1')),
      (Icons.auto_awesome_rounded, s.tr('pro_perk_2')),
      (Icons.animation_rounded, s.tr('pro_perk_3')),
      (Icons.bookmark_added_rounded, s.tr('pro_perk_4')),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Banner — close button placed LAST in Stack so nothing ever blocks taps!
                  SizedBox(
                    height: bannerHeight,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset('assets/images/pro_banner.jpg', fit: BoxFit.cover),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withValues(alpha: 0.58),
                                Colors.black.withValues(alpha: 0.16),
                              ],
                              begin: Alignment.bottomLeft,
                              end: Alignment.topRight,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          bottom: 18,
                          right: 88,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.tr('pro_title'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontSize: isCompact ? 20 : 24,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.tr('pro_subtitle'),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontSize: isCompact ? 12.5 : 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Close button ALWAYS on top with a full 48x48dp hit target!
                        Positioned(
                          right: 10,
                          top: 10,
                          child: Material(
                            color: Colors.black.withValues(alpha: 0.45),
                            shape: const CircleBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => Navigator.of(context).maybePop(),
                              child: const SizedBox(
                                width: 48,
                                height: 48,
                                child: Tooltip(
                                  message: 'Close',
                                  child: Icon(Icons.close_rounded, color: Colors.white, size: 24),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.all(isCompact ? AppTokens.s12 : AppTokens.s16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final p in perks)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: scheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(p.$1, size: 18, color: scheme.secondary),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    p.$2,
                                    style: theme.textTheme.bodyLarge?.copyWith(fontSize: isCompact ? 14 : 15.5),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: AppTokens.s16),

                        // 3 Low-price Plan Options
                        for (final plan in BillingService.plans)
                          Builder(
                            builder: (context) {
                              final selected = plan.id == _selectedId;
                              final liveProduct = BillingService.instance.detailsFor(plan.id);
                              final priceText = liveProduct?.price ?? plan.fallbackPrice;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: InkWell(
                                  onTap: () => setState(() => _selectedId = plan.id),
                                  borderRadius: BorderRadius.circular(AppTokens.rCard),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? scheme.secondaryContainer.withValues(alpha: 0.55)
                                          : scheme.surface,
                                      borderRadius: BorderRadius.circular(AppTokens.rCard),
                                      border: Border.all(
                                        color: selected ? scheme.secondary : scheme.outline,
                                        width: selected ? 2.2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          selected
                                              ? Icons.radio_button_checked_rounded
                                              : Icons.radio_button_off_rounded,
                                          color: selected ? scheme.secondary : scheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Wrap(
                                                crossAxisAlignment: WrapCrossAlignment.center,
                                                spacing: 8,
                                                runSpacing: 4,
                                                children: [
                                                  Text(s.tr(plan.titleKey), style: theme.textTheme.titleMedium),
                                                  if (plan.highlight)
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: AppTokens.lightAmberContainer,
                                                        borderRadius: BorderRadius.circular(AppTokens.rPill),
                                                      ),
                                                      child: Text(
                                                        s.tr('best_value'),
                                                        style: const TextStyle(
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.w800,
                                                          color: AppTokens.lightAmberText,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 2),
                                              Text(plan.fallbackSub, style: theme.textTheme.bodySmall),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          priceText,
                                          style: theme.textTheme.titleSmall?.copyWith(
                                            color: selected ? scheme.secondary : scheme.onSurface,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                        const SizedBox(height: AppTokens.s8),
                        FilledButton(
                          onPressed: _busy ? null : _subscribe,
                          child: _busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Text(s.tr('subscribe_btn')),
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: TextButton(
                            onPressed: _busy ? null : _restore,
                            child: Text(s.tr('restore_purchases')),
                          ),
                        ),
                        Center(
                          child: Text(
                            s.tr('secure_note'),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        const SizedBox(height: AppTokens.s12),
                      ],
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
}
