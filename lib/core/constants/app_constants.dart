class AppConstants {
  AppConstants._();

  // URL de la politique de confidentialité hébergée (requis Play Store)
  static const String privacyPolicyUrl = 'https://mariekat00.github.io/mankas-music-privacy';

  static const String androidNotificationChannelId = 'com.mankas.music.channel';
  static const String androidNotificationChannelName = 'ManKas Music Playback';
  static const String androidNotificationIcon = 'mipmap/ic_launcher';
  static const String appName = 'ManKas Music';

  static const Duration miniPlayerHeight = Duration(milliseconds: 300);

  // Jamendo API — passez --dart-define=JAMENDO_CLIENT_ID=xxx au build
  static const String jamendoClientId = String.fromEnvironment('JAMENDO_CLIENT_ID');

  // Catalog sources
  static const List<Map<String, String>> catalogSources = [
    {
      'name': 'Jamendo Music',
      'url': 'https://www.jamendo.com/start',
      'description':
          'Free music under Creative Commons licenses. Over 500,000 tracks from 40,000+ artists.',
      'icon': '🎵',
    },
    {
      'name': 'Internet Archive Audio',
      'url': 'https://archive.org/details/audio',
      'description':
          'Millions of free audio items including music, podcasts, and radio.',
      'icon': '📻',
    },
  ];
}
