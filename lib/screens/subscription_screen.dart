import '../theme/app_theme.dart';
import '../state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/subscription_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _selectedPlan = true; // false = monthly, true = yearly (recommended)
  bool _isLoading = false;
  bool _isLoadingPackages = false;
  Map<String, Package>? _packages;
  String? _statusNotice;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    if (!SubscriptionService.isConfigured) {
      return;
    }

    setState(() => _isLoadingPackages = true);
    try {
      final packages = await SubscriptionService.getAvailablePackages();
      if (mounted) {
        setState(() {
          _packages = packages;
          _isLoadingPackages = false;
          _statusNotice = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingPackages = false;
          _statusNotice = 'Connecting to store in offline preview mode.';
        });
      }
    }
  }

  Future<void> _handlePurchase() async {
    if (!SubscriptionService.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Store billing is initializing. Please try again shortly.',
          ),
        ),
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_getUserFriendlyError(e))));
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
        const SnackBar(
          content: Text(
            'Store billing is initializing. Please try again shortly.',
          ),
        ),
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
          SnackBar(
            content: Text(
              isPremium
                  ? 'Purchases restored successfully!'
                  : 'No active subscription found.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_getUserFriendlyError(e))));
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
          return 'Purchases are not available on this device. Please check your Google Play Store account.';
        case 'PurchaseCancelledError':
          return 'Purchase was cancelled.';
        case 'StoreProblemError':
          return 'There was a problem with the Play Store. Please try again later.';
        case 'NetworkError':
          return 'Network error. Please check your internet connection.';
        case 'ProductNotAvailableForPurchaseError':
          return 'This product is not currently available for purchase.';
        case 'ProductAlreadyPurchasedError':
          return 'You already own this subscription. Try restoring purchases.';
        default:
          return e.message ?? 'An unexpected error occurred.';
      }
    }
    return 'Could not complete request. Please try again.';
  }

  String _cleanPrice(String rawPrice) {
    return rawPrice
        .replaceAll(
          RegExp(
            r'\s*\/(month|mo|year|yr|m|y|week|wk|day)\b',
            caseSensitive: false,
          ),
          '',
        )
        .trim();
  }

  String _formatPrice(Package? package, String fallback) {
    if (package == null) return fallback;
    return _cleanPrice(package.storeProduct.priceString);
  }

  String _getDiscount(Package? monthly, Package? yearly) {
    if (monthly == null || yearly == null) return 'SAVE 50%';
    try {
      final mPrice = monthly.storeProduct.price;
      final yPrice = yearly.storeProduct.price;
      final fullYear = mPrice * 12;
      final discount = ((fullYear - yPrice) / fullYear * 100).round();
      if (discount > 0) return 'SAVE $discount%';
    } catch (_) {}
    return 'BEST VALUE';
  }

  String _getYearlyMonthlyEquivalent(Package? yearly) {
    if (yearly != null) {
      try {
        final price = yearly.storeProduct.price;
        final monthlyVal = price / 12;
        return '\$${monthlyVal.toStringAsFixed(2)} / mo';
      } catch (_) {}
    }
    return '\$2.50 / mo';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final monthlyPkg = _packages?['monthly'];
    final yearlyPkg = _packages?['yearly'];

    final monthlyPrice = _formatPrice(monthlyPkg, '\$4.99');
    final yearlyPrice = _formatPrice(yearlyPkg, '\$29.99');
    final discountBadge = _getDiscount(monthlyPkg, yearlyPkg);
    final yearlyPerMonth = _getYearlyMonthlyEquivalent(yearlyPkg);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DevKit Pro',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (_isLoadingPackages)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            // Refined Pro Badge & Header
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.brand.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.brand.withValues(alpha: 0.22),
                    width: 0.8,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.crown, size: 12, color: AppTheme.brand),
                    SizedBox(width: 5),
                    Text(
                      'PREMIUM ACCESS',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.brand,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Unlock Full Access',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Power up your workflow with full offline access to all developer tools and smart features.',
              style: TextStyle(
                fontSize: 13,
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.35,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Subtle Feature List Container
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.6,
                  ),
                  width: 0.9,
                ),
              ),
              child: const Column(
                children: [
                  _FeatureItem(
                    icon: LucideIcons.shield,
                    title: 'Hash Generator',
                    description: 'MD5, SHA-1, SHA-256 and HMAC algorithms',
                  ),
                  SizedBox(height: 12),
                  _FeatureItem(
                    icon: LucideIcons.search,
                    title: 'Regex Tester',
                    description: 'Live pattern match testing and diagnostics',
                  ),
                  SizedBox(height: 12),
                  _FeatureItem(
                    icon: LucideIcons.gitCompare,
                    title: 'Diff Checker',
                    description:
                        'Instant side-by-side text difference comparisons',
                  ),
                  SizedBox(height: 12),
                  _FeatureItem(
                    icon: LucideIcons.sparkles,
                    title: 'Unlimited AI Chat',
                    description:
                        'Full access to coding guidance and syntax support',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (_statusNotice != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.info,
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _statusNotice!,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Yearly Plan Card
            _PlanCard(
              title: 'Annual Plan',
              badge: discountBadge,
              price: yearlyPrice,
              period: '/ year',
              helperText: 'Just $yearlyPerMonth • Billed annually',
              isSelected: _selectedPlan,
              onTap: () => setState(() => _selectedPlan = true),
            ),
            const SizedBox(height: 10),

            // Monthly Plan Card
            _PlanCard(
              title: 'Monthly Plan',
              price: monthlyPrice,
              period: '/ month',
              helperText: 'Billed monthly • Cancel anytime',
              isSelected: !_selectedPlan,
              onTap: () => setState(() => _selectedPlan = false),
            ),
            const SizedBox(height: 20),

            // CTA Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _isLoading ? null : _handlePurchase,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.brand,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        _selectedPlan
                            ? 'Continue with Annual Plan • $yearlyPrice/yr'
                            : 'Continue with Monthly Plan • $monthlyPrice/mo',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),

            // Restore Purchases
            Center(
              child: TextButton(
                onPressed: _isLoading ? null : _handleRestore,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(
                  'Restore Purchases',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),

            // Disclaimer / Terms
            Text(
              'Subscriptions automatically renew unless canceled. You can cancel anytime in Google Play Store settings.',
              style: TextStyle(
                fontSize: 11,
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.7,
                ),
                height: 1.35,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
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
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppTheme.brand.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: AppTheme.brand, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 1.5),
              Text(
                description,
                style: TextStyle(
                  fontSize: 11.5,
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.25,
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
    required this.period,
    required this.helperText,
    this.badge,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String price;
  final String period;
  final String helperText;
  final String? badge;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.brand.withValues(alpha: 0.06)
              : theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppTheme.brand.withValues(alpha: 0.8)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
            width: isSelected ? 1.4 : 0.9,
          ),
        ),
        child: Row(
          children: [
            // Custom Radio Dot
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppTheme.brand
                      : theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.4,
                        ),
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.brand,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),

            // Plan Title & Helper Line
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.brand.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            badge!,
                            style: const TextStyle(
                              fontSize: 9,
                              color: AppTheme.brand,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    helperText,
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Price & Period
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 2),
                Text(
                  period,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
