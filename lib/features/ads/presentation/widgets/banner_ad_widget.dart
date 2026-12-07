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

    final bannerWidth = _bannerAd?.size.width.toDouble() ?? 320.0;
    final bannerHeight = _bannerAd?.size.height.toDouble() ?? 50.0;

    final surfaceColor = isDark
        ? colorScheme.surfaceContainer
        : colorScheme.primaryContainer.withValues(alpha: 0.42);
    final closeBackground = isDark
        ? colorScheme.surfaceContainerHighest
        : Colors.white;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;

        return Container(
          width: maxWidth,
          margin: widget.margin ?? EdgeInsets.zero,
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.22),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: isDark ? 0.12 : 0.1),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: IconButton(
                    key: const Key('banner_ad_close_button'),
                    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: _handleDismiss,
                    style: IconButton.styleFrom(
                      backgroundColor: closeBackground,
                      foregroundColor: colorScheme.primary,
                      minimumSize: const Size(48, 48),
                      tapTargetSize: MaterialTapTargetSize.padded,
                      padding: EdgeInsets.zero,
                    ),
                    icon: const Icon(Icons.close_rounded, size: 22),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Center(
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
                              child: Center(
                                child: Text(
                                  'Waselni Ad Banner',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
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
        );
      },
    );
  }
}
