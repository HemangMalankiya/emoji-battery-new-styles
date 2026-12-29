import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class ProPlan {
  final String id;
  final String titleKey;
  final String fallbackPrice;
  final String fallbackSub;
  final bool isLifetime;
  final bool highlight;

  const ProPlan({
    required this.id,
    required this.titleKey,
    required this.fallbackPrice,
    required this.fallbackSub,
    this.isLifetime = false,
    this.highlight = false,
  });
}

/// Google Play Billing wrapper for Emoji Battery Pro (low-price consumer plans).
/// Configure the matching product IDs in Google Play Console before production release.
class BillingService {
  BillingService._();
  static final BillingService instance = BillingService._();

  static const String weeklyId = 'voltmood_pro_weekly';
  static const String yearlyId = 'voltmood_pro_yearly';
  static const String lifetimeId = 'voltmood_pro_lifetime';

  static const List<ProPlan> plans = [
    ProPlan(
      id: weeklyId,
      titleKey: 'plan_weekly',
      fallbackPrice: '₹29 / week',
      fallbackSub: 'Try all Pro themes',
    ),
    ProPlan(
      id: yearlyId,
      titleKey: 'plan_yearly',
      fallbackPrice: '₹299 / year',
      fallbackSub: 'Just ₹25/month · Save 80%',
      highlight: true,
    ),
    ProPlan(
      id: lifetimeId,
      titleKey: 'plan_lifetime',
      fallbackPrice: '₹499 once',
      fallbackSub: 'Pay once, keep forever',
      isLifetime: true,
    ),
  ];

  final Map<String, ProductDetails> _products = {};
  StreamSubscription<List<PurchaseDetails>>? _sub;
  bool _available = false;

  bool get isStoreAvailable => _available;

  ProductDetails? detailsFor(String id) => _products[id];

  Future<void> initialize({required void Function(bool unlocked) onEntitlementChanged}) async {
    if (kIsWeb) return;
    try {
      _available = await InAppPurchase.instance.isAvailable();
      if (!_available) return;

      _sub ??= InAppPurchase.instance.purchaseStream.listen((purchases) async {
        for (final p in purchases) {
          if (p.status == PurchaseStatus.purchased || p.status == PurchaseStatus.restored) {
            onEntitlementChanged(true);
            if (p.pendingCompletePurchase) {
              await InAppPurchase.instance.completePurchase(p);
            }
          }
        }
      });

      final response = await InAppPurchase.instance.queryProductDetails(
        {weeklyId, yearlyId, lifetimeId},
      );
      for (final d in response.productDetails) {
        _products[d.id] = d;
      }
    } catch (_) {
      _available = false;
    }
  }

  Future<bool> purchase(ProPlan plan) async {
    final details = _products[plan.id];
    if (!_available || details == null) {
      // Store products are not yet registered in Play Console.
      return false;
    }
    final param = PurchaseParam(productDetails: details);
    if (plan.isLifetime) {
      return InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
    }
    return InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
  }

  Future<void> restorePurchases() async {
    if (!_available) return;
    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (_) {}
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
