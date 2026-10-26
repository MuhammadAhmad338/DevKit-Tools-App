import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../services/subscription_service.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _selectedPlan = false; // false = monthly, true = yearly
  bool _isLoading = false;
  bool _isLoadingPackages = true;
  Map<String, Package>? _packages;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    if (!SubscriptionService.isConfigured) {
      if (mounted) {
        setState(() {
          _isLoadingPackages = false;
          _errorMessage = 'RevenueCat not configured. Please add your API key in subscription_service.dart to enable subscriptions.';
        });
      }
      return;
    }
    
    setState(() => _isLoadingPackages = true);
    try {
      final packages = await SubscriptionService.getAvailablePackages();
      if (mounted) {
        setState(() {
          _packages = packages;
          _isLoadingPackages = false;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingPackages = false;
          _errorMessage = 'Failed to load subscription options: $e';
        });
      }
    }
  }

  Future<void> _handlePurchase() async {
    if (!SubscriptionService.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('RevenueCat not configured. Please add your API key.')),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    try {
      if (_selectedPlan) {
        await SubscriptionService.purchaseYearly();
      } else {
        await SubscriptionService.purchaseMonthly();
      }
      final isPremium = await SubscriptionService.isPremium();
      if (mounted) {
        AppStateScope.of(context).setPremium(isPremium);
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_getUserFriendlyError(e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleRestore() async {
    if (!SubscriptionService.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('RevenueCat not configured. Please add your API key.')),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    try {
      await SubscriptionService.restorePurchases();
      final isPremium = await SubscriptionService.isPremium();
      if (mounted) {
        AppStateScope.of(context).setPremium(isPremium);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Purchases restored')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_getUserFriendlyError(e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getUserFriendlyError(Object e) {
    if (e is PlatformException) {
      final code = e.details?['readableErrorCode']?.toString() ?? '';
      switch (code) {
        case 'PurchaseNotAllowedError':
          return 'Purchases are not available on this device. Please check your Google Play Store and account setup.';
        case 'PurchaseCancelledError':
          return 'Purchase was cancelled.';
        case 'StoreProblemError':
          return 'There was a problem with the Play Store. Please try again later.';
        case 'NetworkError':
          return 'Network error. Please check your internet connection and try again.';
        case 'ProductNotAvailableForPurchaseError':
          return 'This product is not available for purchase right now.';
        case 'ProductAlreadyPurchasedError':
          return 'You already own this subscription. Try restoring purchases.';
        default:
          final msg = e.message ?? 'An unexpected error occurred.';
          return msg;
      }
    }
    return 'An unexpected error occurred. Please try again.';
  }

  String _formatPrice(Package package) {
    return package.storeProduct.priceString;
  }

  String _getPeriodString(Package package) {
    final product = package.storeProduct;
    if (product.subscriptionPeriod == null) return '';
    
    final period = product.subscriptionPeriod!;
    
    // Parse the period string (e.g., "P1M" for 1 month, "P1Y" for 1 year)
    if (period.contains('Y')) {
      return '/year';
    } else if (period.contains('M')) {
      return '/month';
    } else if (period.contains('W')) {
      return '/week';
    } else if (period.contains('D')) {
      return '/day';
    }
    
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upgrade to Premium'),
      ),
      body: SafeArea(
        child: _isLoadingPackages
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(LucideIcons.alertCircle, size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _loadPackages,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      const Icon(
                        LucideIcons.crown,
                        size: 64,
                        color: AppTheme.brand,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Unlock All Features',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Get access to advanced developer tools',
                        style: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      _FeatureItem(
                        icon: LucideIcons.shield,
                        title: 'Hash Generator',
                        description: 'MD5, SHA-1, SHA-256 hashes',
                      ),
                      const SizedBox(height: 16),
                      _FeatureItem(
                        icon: LucideIcons.search,
                        title: 'Regex Tester',
                        description: 'Test and debug regular expressions',
                      ),
                      const SizedBox(height: 16),
                      _FeatureItem(
                        icon: LucideIcons.gitCompare,
                        title: 'Diff Checker',
                        description: 'Compare texts and find differences',
                      ),
                      const SizedBox(height: 32),
                      if (_packages != null) ...[
                        _PlanCard(
                          title: 'Monthly',
                          price: _formatPrice(_packages!['monthly']!),
                          period: _getPeriodString(_packages!['monthly']!),
                          isSelected: !_selectedPlan,
                          onTap: () => setState(() => _selectedPlan = false),
                        ),
                        const SizedBox(height: 12),
                        _PlanCard(
                          title: 'Yearly',
                          price: _formatPrice(_packages!['yearly']!),
                          period: _getPeriodString(_packages!['yearly']!),
                          subtitle: _getDiscount(_packages!['monthly']!, _packages!['yearly']!),
                          isSelected: _selectedPlan,
                          onTap: () => setState(() => _selectedPlan = true),
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _isLoading ? null : _handlePurchase,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.brand,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(
                                  _selectedPlan ? 'Subscribe Yearly' : 'Subscribe Monthly',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: _isLoading ? null : _handleRestore,
                          child: const Text('Restore Purchases'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Cancel anytime. No commitment.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
      ),
    );
  }

  String _getDiscount(Package monthly, Package yearly) {
    try {
      final monthlyPrice = monthly.storeProduct.price;
      final yearlyPrice = yearly.storeProduct.price;
      final monthlyYearlyPrice = monthlyPrice * 12;
      final discount = ((monthlyYearlyPrice - yearlyPrice) / monthlyYearlyPrice * 100).round();
      return 'Save $discount%';
    } catch (e) {
      return 'Best value';
    }
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.brand.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.brand, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    this.period,
    this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String price;
  final String? period;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.brand.withValues(alpha: 0.1)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.brand : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppTheme.brand
                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                  width: 2,
                ),
                color: isSelected ? AppTheme.brand : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppTheme.brand : null,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.brand.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.brand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  price,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? AppTheme.brand : null,
                  ),
                ),
                if (period != null) ...[
                  const SizedBox(width: 2),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      period!,
                      style: TextStyle(
                        fontSize: 13,
                        color: isSelected
                            ? AppTheme.brand
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
