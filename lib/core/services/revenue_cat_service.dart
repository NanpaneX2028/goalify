import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class RevenueCatService {
  // Fournir les clés via --dart-define=REVENUECAT_ANDROID_KEY=... / REVENUECAT_IOS_KEY=...
  static const String _apiKeyAndroid = String.fromEnvironment(
    'REVENUECAT_ANDROID_KEY',
    defaultValue: 'goog_YOUR_REVENUECAT_PUBLIC_KEY',
  );
  static const String _apiKeyIOS = String.fromEnvironment(
    'REVENUECAT_IOS_KEY',
    defaultValue: 'appl_YOUR_REVENUECAT_PUBLIC_KEY',
  );

  static bool get isConfigured {
    final activeKey = defaultTargetPlatform == TargetPlatform.android
        ? _apiKeyAndroid
        : _apiKeyIOS;
    return activeKey.isNotEmpty && !activeKey.contains('YOUR_REVENUECAT');
  }

  static Future<void> init(String userId) async {
    if (!isConfigured) {
      if (kDebugMode) {
        debugPrint('ℹ️ [REVENUECAT] Clés publiques non configurées — SDK en attente');
      }
      return;
    }

    try {
      if (kDebugMode) {
        await Purchases.setLogLevel(LogLevel.debug);
      }

      final configuration = PurchasesConfiguration(
        defaultTargetPlatform == TargetPlatform.android ? _apiKeyAndroid : _apiKeyIOS,
      )..appUserID = userId.isNotEmpty ? userId : null;

      await Purchases.configure(configuration);
      if (kDebugMode) {
        debugPrint('✅ [REVENUECAT] SDK initialisé');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [REVENUECAT INIT FAIL] $e');
    }
  }

  static Future<Offerings?> getOfferings() async {
    if (!isConfigured) return null;
    try {
      return await Purchases.getOfferings();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [REVENUECAT OFFERINGS FAIL] $e');
      return null;
    }
  }

  static Future<bool> purchasePackage(Package package) async {
    if (!isConfigured) return false;
    try {
      final customerInfo = await Purchases.purchasePackage(package);
      return customerInfo.entitlements.all['premium']?.isActive ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [REVENUECAT PURCHASE FAIL] $e');
      return false;
    }
  }

  static Future<bool> restorePurchases() async {
    if (!isConfigured) return false;
    try {
      final customerInfo = await Purchases.restorePurchases();
      return customerInfo.entitlements.all['premium']?.isActive ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [REVENUECAT RESTORE FAIL] $e');
      return false;
    }
  }
}
