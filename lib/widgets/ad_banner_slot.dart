import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../core/services/ads_service.dart';

/// Non-intrusive, respectful banner slot anchored safely above system gesture area.
/// Automatically hides itself for Pro users or when ads cannot load.
class AdBannerSlot extends StatefulWidget {
  final bool isPro;
  const AdBannerSlot({super.key, required this.isPro});

  @override
  State<AdBannerSlot> createState() => _AdBannerSlotState();
}

class _AdBannerSlotState extends State<AdBannerSlot> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isPro && !kIsWeb && AdsService.instance.isInitialized) {
      _loadBanner();
    }
  }

  @override
  void didUpdateWidget(covariant AdBannerSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPro && _banner != null) {
      _banner?.dispose();
      _banner = null;
      _loaded = false;
    } else if (!widget.isPro && _banner == null && !kIsWeb && AdsService.instance.isInitialized) {
      _loadBanner();
    }
  }

  void _loadBanner() {
    if (!AdsService.instance.isInitialized) return;
    try {
      final ad = BannerAd(
        adUnitId: AdsService.bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (mounted) setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, _) {
            ad.dispose();
            if (mounted) {
              setState(() {
                _banner = null;
                _loaded = false;
              });
            }
          },
        ),
      );
      _banner = ad;
      ad.load();
    } catch (_) {
      _banner = null;
    }
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isPro || !_loaded || _banner == null) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outline)),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: _banner!.size.width.toDouble(),
        height: _banner!.size.height.toDouble(),
        child: AdWidget(ad: _banner!),
      ),
    );
  }
}
