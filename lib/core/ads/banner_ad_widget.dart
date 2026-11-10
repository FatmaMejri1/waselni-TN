import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_helper.dart';

/// Reusable banner advertisement widget placed discreetly on the Home screen.
/// Automatically collapses to [SizedBox.shrink] if the ad fails to load or on
/// unsupported platforms (web, desktop, unit tests).
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({
    super.key,
    this.adUnitId,
    this.adSize = AdSize.banner,
  });

  /// Custom Ad Unit ID (defaults to [AdHelper.bannerAdUnitId]).
  final String? adUnitId;

  /// Ad size (defaults to standard 320x50 [AdSize.banner]).
  final AdSize adSize;

  /// For testing purposes only: can be toggled to mock ad loading in tests.
  @visibleForTesting
  static bool forceDisableInTests = true;

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  bool get _shouldSkipAd {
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
            debugPrint('BannerAd failed to load: ${error.message} (${error.code})');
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

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_shouldSkipAd || !_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
            width: 0.5,
          ),
        ),
      ),
      child: SizedBox(
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      ),
    );
  }
}
