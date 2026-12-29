import 'package:flutter/material.dart';
import '../core/services/ads_service.dart';
import '../core/services/app_state.dart';
import '../screens/paywall_screen.dart';

/// Shared helper ensuring free users have an active internet connection and
/// complete a Rewarded Ad before unlocking/adding a new sticker, live pack, or Pro theme.
/// Pro users always bypass ads & internet checks immediately.
class RewardGate {
  RewardGate._();

  static Future<bool> ensureUnlocked(
    BuildContext context, {
    required AppState state,
    required String itemKey,
  }) async {
    if (state.isPro || state.isItemUnlocked(itemKey)) {
      return true;
    }

    // Brief loading indicator while checking internet and loading/showing rewarded ad
    var loaderShown = false;
    if (context.mounted) {
      loaderShown = true;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PopScope(
          canPop: false,
          child: Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Checking connection & loading ad...'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final result = await AdsService.instance.showRewardedUnlock();

    if (loaderShown && context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }

    if (result == RewardResult.earned) {
      await state.grantRewardUnlock(itemKey);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unlocked for 24 hours!')),
        );
      }
      return true;
    }

    if (!context.mounted) return false;

    if (result == RewardResult.noInternet) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.wifi_off_rounded, size: 32),
          title: const Text('Internet required'),
          content: const Text(
            'Turn on mobile data or Wi-Fi to watch a short reward ad and unlock this sticker — or upgrade to Pro for instant offline access without ads.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => PaywallScreen(state: state)),
                );
              },
              child: const Text('Go Pro'),
            ),
          ],
        ),
      );
      return false;
    }

    if (result == RewardResult.adUnavailable) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.cloud_off_rounded, size: 32),
          title: const Text('Reward ad unavailable'),
          content: const Text(
            'Please check your internet connection and try again in a moment, or upgrade to Pro to unlock everything immediately.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => PaywallScreen(state: state)),
                );
              },
              child: const Text('Go Pro'),
            ),
          ],
        ),
      );
      return false;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Watch the full reward ad to unlock and apply this sticker.'),
      ),
    );
    return false;
  }
}
