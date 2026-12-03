import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class RevenueCatService {
  // Remplacer par vos clés publiques d'API RevenueCat depuis app.revenuecat.com
  static const String _apiKeyAndroid = 'goog_YOUR_REVENUECAT_PUBLIC_KEY';
  static const String _apiKeyIOS = 'appl_YOUR_REVENUECAT_PUBLIC_KEY';

  static Future<void> init(String userId) async {
    try {
      if (kDebugMode) {
        await Purchases.setLogLevel(LogLevel.debug);
      }

      final configuration = PurchasesConfiguration(
        defaultTargetPlatform == TargetPlatform.android ? _apiKeyAndroid : _apiKeyIOS,
      )..appUserID = userId.isNotEmpty ? userId : null;

      await Purchases.configure(configuration);
      debugPrint('✅ [REVENUECAT] SDK initialisé pour l\'utilisateur: $userId');
    } catch (e) {
      debugPrint('⚠️ [REVENUECAT INIT FAIL] $e');
    }
  }

  static Future<Offerings?> getOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      return offerings;
    } catch (e) {
      debugPrint('⚠️ [REVENUECAT OFFERINGS FAIL] $e');
      return null;
    }
  }

  static Future<bool> purchasePackage(Package package) async {
    try {
      final customerInfo = await Purchases.purchasePackage(package);
      final isPremium = customerInfo.entitlements.all['premium']?.isActive ?? false;
      return isPremium;
    } catch (e) {
      debugPrint('⚠️ [REVENUECAT PURCHASE FAIL] $e');
      return false;
    }
  }

  static Future<bool> restorePurchases() async {
    try {
      final customerInfo = await Purchases.restorePurchases();
      final isPremium = customerInfo.entitlements.all['premium']?.isActive ?? false;
      return isPremium;
    } catch (e) {
      debugPrint('⚠️ [REVENUECAT RESTORE FAIL] $e');
      return false;
    }
  }
}
