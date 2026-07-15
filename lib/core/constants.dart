class AppConstants {
  static const String appName = 'Smart Age';
  static const String appVersion = '1.0.0';
  static const String packageId = 'com.app.smartage';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageId';
  static const String hiveBoxHistory = 'history_box';
  static const String hiveBoxProfiles = 'profiles_box';
  static const String hiveBoxFavorites = 'favorites_box';
  static const String hiveBoxSettings = 'settings_box';
  static const String hiveBoxBackup = 'backup_box';
  static const String privacyPolicyUrl = 'https://benimad.github.io/age/';
  static const int adIntervalCalculations = 4;

  // NOTE: These are Google's official TEST ad units. Replace with your real
  // AdMob unit IDs (and the AdMob app ID in AndroidManifest.xml) before
  // switching ads to production.
  static const String adBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String adInterstitialId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String adRewardedId = 'ca-app-pub-3940256099942544/5224354917';
}
