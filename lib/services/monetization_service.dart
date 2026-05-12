import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';


class MonetizationService {
  static final MonetizationService _instance = MonetizationService._internal();
  factory MonetizationService() => _instance;
  MonetizationService._internal();

  // State Variables
  bool _isPremium = false;
  int _equalsPressCount = 0;
  int _lastInterstitialEpoch = 0; // Milliseconds since epoch
  int _interstitialCountSession = 0;

  // Constants (Test IDs)
  static const String _bannerAdIdAndroid = 'ca-app-pub-9824104717227726/3525254254'; // Android Production Banner
  static const String _bannerAdIdiOS = 'ca-app-pub-3940256099942544/2934735716'; // iOS Test Banner
  static const String _interstitialAdIdAndroid = 'ca-app-pub-9824104717227726/1234132833'; // Android Production Interstitial
  static const String _interstitialAdIdiOS = 'ca-app-pub-3940256099942544/4411468910'; // iOS Test Interstitial
  
  static const int _interstitialCooldownMs = 120 * 1000; // 120 seconds
  static const int _maxInterstitialsPerSession = 3;
  static const int _pressThreshold = 7;

  InterstitialAd? _interstitialAd;
  bool _isInterstitialLoading = false;

  // Getters
  // Premium is removed, effectively always false for "Ads Enabled".
  // If user wanted "Free Ad-Free", this should be true.
  // Based on request to "Remove app in buy", we keep ads but remove buy option.
  bool get isPremium => false; 

  String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return _bannerAdIdAndroid;
    } else if (Platform.isIOS) {
      return _bannerAdIdiOS;
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  Future<void> init() async {
    // Initialize Ads only on mobile
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
       await MobileAds.instance.initialize();
       _loadInterstitialAd();
    }
  }

  // RevenueCat Logic Removed

  void _loadInterstitialAd() {
    if (isPremium || _isInterstitialLoading) return;
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;

    _isInterstitialLoading = true;
    InterstitialAd.load(
      adUnitId: Platform.isAndroid ? _interstitialAdIdAndroid : _interstitialAdIdiOS,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _isInterstitialLoading = false;
          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (InterstitialAd ad) {
              ad.dispose();
              _loadInterstitialAd(); // Preload next
            },
            onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
              ad.dispose();
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('InterstitialAd failed to load: $error');
          _isInterstitialLoading = false;
        },
      ),
    );
  }

  // Interstitial Triggers
  void incrementEqualsPressCount() {
    if (isPremium) return;
    _equalsPressCount++;
    _checkAndShowInterstitial();
  }

  void onFinanceCalculation() {
    if (isPremium) return;
    _checkAndShowInterstitial();
  }

  void _checkAndShowInterstitial() {
    if (isPremium) return;
    if (_interstitialCountSession >= _maxInterstitialsPerSession) return;

    final int now = DateTime.now().millisecondsSinceEpoch;
    final bool isCooldownOver = (now - _lastInterstitialEpoch) >= _interstitialCooldownMs;

    if (_equalsPressCount >= _pressThreshold && isCooldownOver) {
      _tryShowInterstitial();
    }
  }
  
  // Refined API
  void checkCalculatorTrigger() {
    if (isPremium) return;
    _equalsPressCount++;
    if (_equalsPressCount >= _pressThreshold) {
       _tryShowInterstitial();
    }
  }

  void checkFinanceTrigger() {
    if (isPremium) return;
    _tryShowInterstitial();
  }

  void _tryShowInterstitial() {
     if (_interstitialCountSession >= _maxInterstitialsPerSession) {
       _equalsPressCount = 0; 
       return;
     }

     final int now = DateTime.now().millisecondsSinceEpoch;
     if ((now - _lastInterstitialEpoch) < _interstitialCooldownMs) {
        // Cooldown active
        if (_equalsPressCount >= _pressThreshold) _equalsPressCount = 0; 
        return;
     }

     if (_interstitialAd != null) {
       _interstitialAd!.show();
       _interstitialCountSession++;
       _lastInterstitialEpoch = DateTime.now().millisecondsSinceEpoch;
       _equalsPressCount = 0;
       _interstitialAd = null; // Cleared, will reload in callback
     } else {
       // Ad not ready, just reset counter
       _equalsPressCount = 0;
       _loadInterstitialAd();
     }
  }
}
