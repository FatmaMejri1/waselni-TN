import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../../core/ads/ad_helper.dart';

/// Reusable dismissible AdMob banner matching Waselni's mint-green UI.
///
/// The SDK owns the creative size ([AdSize.banner], 320×50). Visual presence
/// comes from a full-width rounded container, padding, and a 48px close button.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({
    super.key,
    this.adUnitId,
    this.adSize = AdSize.banner,
    this.onDismiss,
    this.margin,
  });

  /// Custom Ad Unit ID (defaults to [AdHelper.bannerAdUnitId]).
  final String? adUnitId;

  /// Ad size (defaults to standard 320×50 [AdSize.banner]).
  final AdSize adSize;

  /// Optional callback invoked when the user dismisses the ad with the X button.
  final VoidCallback? onDismiss;

  /// Optional outer margins.
  final EdgeInsetsGeometry? margin;

  /// For testing purposes only: skips native ad loading in headless tests.
  @visibleForTesting
  static bool forceDisableInTests = true;

  /// For testing purposes only: displays a simulated ad placeholder.
  @visibleForTesting
  static bool forceShowPlaceholderForTesting = false;

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _isDismissedLocally = false;

  bool get _shouldSkipAd {
    if (BannerAdWidget.forceShowPlaceholderForTesting) return false;
    if (kIsWeb) return true;
    if (BannerAdWidget.forceDisableInTests) {
      try {
        if (Platform.environment.containsKey('FLUTTER_TEST')) {
          return true;
        }
      } catch (_) {}
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    if (_shouldSkipAd) return;

    if (BannerAdWidget.forceShowPlaceholderForTesting) {
      setState(() => _isLoaded = true);
      return;
    }

    try {
      _bannerAd = BannerAd(
        adUnitId: widget.adUnitId ?? AdHelper.bannerAdUnitId,
        size: widget.adSize,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (mounted) {
              setState(() => _isLoaded = true);
            }
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint(
              'BannerAd failed to load: ${error.message} (${error.code})',
            );
            ad.dispose();
            if (mounted) {
              setState(() {
                _isLoaded = false;
                _bannerAd = null;
              });
            }
          },
        ),
      );

      _bannerAd!.load();
    } catch (e) {
      debugPrint('BannerAd initialization error: $e');
    }
  }

  void _handleDismiss() {
    if (!mounted || _isDismissedLocally) return;

    setState(() => _isDismissedLocally = true);
    _bannerAd?.dispose();
    _bannerAd = null;
    widget.onDismiss?.call();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDismissedLocally) {
      return const SizedBox.shrink();
    }

    if (_shouldSkipAd && !BannerAdWidget.forceShowPlaceholderForTesting) {
      return const SizedBox.shrink();
    }

    if (!_isLoaded && !BannerAdWidget.forceShowPlaceholderForTesting) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final languageCode =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'fr';
    final sponsoredLabel = switch (languageCode) {
      'ar' => 'ممول',
      'en' => 'Sponsored',
      _ => 'Sponsorisé',
    };

    final bannerWidth = _bannerAd?.size.width.toDouble() ?? 320.0;
    final bannerHeight = _bannerAd?.size.height.toDouble() ?? 50.0;

    final cardGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF132620),
              Color(0xFF18352B),
              Color(0xFF1D4235),
            ],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFEAFBF3),
              Color(0xFFD6F7E8),
              Color(0xFFC1F0DC),
            ],
          );

    final borderColor = isDark
        ? colorScheme.primary.withValues(alpha: 0.35)
        : Colors.white.withValues(alpha: 0.85);
    final closeBackground = isDark
        ? colorScheme.surfaceContainerHighest
        : Colors.white;
    final adFrameColor = isDark ? colorScheme.surface : Colors.white;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;

        return Container(
          width: maxWidth,
          margin: widget.margin ?? EdgeInsets.zero,
          decoration: BoxDecoration(
            gradient: cardGradient,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: isDark ? 0.24 : 0.12),
                blurRadius: 16,
                spreadRadius: -2,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                top: -28,
                right: -18,
                child: IgnorePointer(
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primary.withValues(
                        alpha: isDark ? 0.18 : 0.10,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -36,
                left: -24,
                child: IgnorePointer(
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(
                        alpha: isDark ? 0.05 : 0.35,
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 2, 4, 0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.10)
                                : colorScheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: 11,
                                color: isDark
                                    ? const Color(0xFF6EE7B7)
                                    : colorScheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                sponsoredLabel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                  color: isDark
                                      ? colorScheme.onSurface
                                      : colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Semantics(
                          button: true,
                          label: MaterialLocalizations.of(context)
                              .closeButtonTooltip,
                          child: Tooltip(
                            message: MaterialLocalizations.of(context)
                                .closeButtonTooltip,
                            child: Material(
                              type: MaterialType.transparency,
                              child: InkWell(
                                key: const Key('banner_ad_close_button'),
                                onTap: _handleDismiss,
                                borderRadius: BorderRadius.circular(18),
                                child: SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Center(
                                    child: Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: closeBackground,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: isDark ? 0.25 : 0.08,
                                            ),
                                            blurRadius: 4,
                                            offset: const Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 15,
                                        color: isDark
                                            ? colorScheme.onSurface
                                            : colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: adFrameColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colorScheme.primary.withValues(
                            alpha: isDark ? 0.22 : 0.10,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.20 : 0.04,
                            ),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: bannerWidth,
                            height: bannerHeight,
                            child: _bannerAd != null
                                ? AdWidget(ad: _bannerAd!)
                                : DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: colorScheme.surfaceContainerHighest
                                          .withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.directions_transit_rounded,
                                          size: 18,
                                          color: colorScheme.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Waselni Ad Banner',
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
