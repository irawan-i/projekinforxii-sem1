import 'dart:io';

/// Branding and connection settings. Pass API_BASE_URL with --dart-define.
abstract final class AppConfig {
  static const name = 'KEBAB';
  static const tagline = '';
  static const categories = [
    'School life',
    'Society',
    'Technology',
    'Environment',
    'Club news',
  ];
  static const stances = ['Exploring', 'For', 'Against'];
  static const topicTags = [
    'school-life',
    'society',
    'technology',
    'environment',
    'club-news',
  ];
  static const languageTags = ['english', 'b-indo'];
  static const preview = bool.fromEnvironment('PREVIEW');
  static String get apiBaseUrl =>
      const String.fromEnvironment('API_BASE_URL').isNotEmpty
      ? const String.fromEnvironment('API_BASE_URL')
      : Platform.isAndroid
      ? 'http://10.0.2.2:8080'
      : 'http://127.0.0.1:8080';
}
