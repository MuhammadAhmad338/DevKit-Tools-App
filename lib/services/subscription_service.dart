import 'package:purchases_flutter/purchases_flutter.dart';

class SubscriptionService {
  static const String _apiKey = 'goog_EXgEucUeLrATFkbEtwtrXTuBJfo';
  static bool _isConfigured = false;

  // Product IDs - These should match your RevenueCat dashboard configuration
  static const String monthlyProductId = 'com.devkittools.app.monthly';
  static const String yearlyProductId = 'com.devkittools.app.yearly';
  static const String entitlementId = 'premium';

  // Offering ID - This should match your RevenueCat offering configuration
  static const String offeringId = 'default';

  static Future<void> configure() async {
    if (_isConfigured) return;

    if (_apiKey == 'YOUR_REVENUECAT_API_KEY') {
      print('RevenueCat API key not set. Skipping configuration.');
      return;
    }

    try {
      await Purchases.configure(PurchasesConfiguration(_apiKey));
      _isConfigured = true;
    } catch (e) {
      print('Failed to configure RevenueCat: $e');
    }
  }

  static bool get isConfigured => _isConfigured;

  static Future<bool> isPremium() async {
    if (!_isConfigured) return false;
    
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      return customerInfo.entitlements.all[entitlementId]?.isActive ?? false;
    } catch (e) {
      print('Failed to check premium status: $e');
      return false;
    }
  }

  static Future<Map<String, Package>> getAvailablePackages() async {
    if (!_isConfigured) {
      throw Exception('RevenueCat not configured. Please add your API key.');
    }
    
    try {
      final offerings = await Purchases.getOfferings();
      final currentOffering = offerings.current;
      
      if (currentOffering == null) {
        throw Exception('No offerings available');
      }

      return {
        'monthly': currentOffering.monthly!,
        'yearly': currentOffering.annual!,
      };
    } catch (e) {
      print('Failed to get available packages: $e');
      rethrow;
    }
  }

  static Future<void> purchaseMonthly() async {
    if (!_isConfigured) {
      throw Exception('RevenueCat not configured. Please add your API key.');
    }
    
    try {
      final offerings = await Purchases.getOfferings();
      final monthly = offerings.current?.monthly;
      if (monthly != null) {
        await Purchases.purchasePackage(monthly);
      } else {
        throw Exception('Monthly package not available');
      }
    } catch (e) {
      print('Failed to purchase monthly: $e');
      rethrow;
    }
  }

  static Future<void> purchaseYearly() async {
    if (!_isConfigured) {
      throw Exception('RevenueCat not configured. Please add your API key.');
    }
    
    try {
      final offerings = await Purchases.getOfferings();
      final yearly = offerings.current?.annual;
      if (yearly != null) {
        await Purchases.purchasePackage(yearly);
      } else {
        throw Exception('Yearly package not available');
      }
    } catch (e) {
      print('Failed to purchase yearly: $e');
      rethrow;
    }
  }

  static Future<void> restorePurchases() async {
    if (!_isConfigured) {
      throw Exception('RevenueCat not configured. Please add your API key.');
    }
    
    try {
      await Purchases.syncPurchases();
    } catch (e) {
      print('Failed to restore purchases: $e');
      rethrow;
    }
  }

  static Future<EntitlementInfo?> getEntitlementInfo() async {
    if (!_isConfigured) return null;
    
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      return customerInfo.entitlements.all[entitlementId];
    } catch (e) {
      print('Failed to get entitlement info: $e');
      return null;
    }
  }

  static Future<CustomerInfo?> getCustomerInfo() async {
    if (!_isConfigured) return null;
    
    try {
      return await Purchases.getCustomerInfo();
    } catch (e) {
      print('Failed to get customer info: $e');
      return null;
    }
  }
}
