import 'package:flutter/foundation.dart';

import 'source_connector.dart';

/// Built-in Google Drive connector.
///
/// This first iteration recognizes and validates shared Drive folder/file
/// links. Listing and downloading content will be implemented through the
/// official Drive API + Google OAuth/Picker, not by scraping Drive's website.
class GoogleDriveConnector implements SourceConnector {
  @override
  String get id => 'google-drive';

  @override
  String get displayName => 'Google Drive';

  @override
  String get description =>
      'Importe HQs, mangás e livros de pastas ou arquivos compartilhados no Drive.';

  @override
  bool supports(String uri) {
    final parsed = Uri.tryParse(uri);
    if (parsed == null || parsed.scheme != 'https') return false;
    return parsed.host == 'drive.google.com' ||
        parsed.host == 'docs.google.com';
  }

  String? extractFileOrFolderId(String shareUrl) {
    final uri = Uri.tryParse(shareUrl);
    if (uri == null || !supports(shareUrl)) return null;

    final segments = uri.pathSegments;
    for (var i = 0; i < segments.length - 1; i++) {
      if (segments[i] == 'folders' || segments[i] == 'd') {
        return segments[i + 1];
      }
    }
    return uri.queryParameters['id'];
  }

  bool isFolderLink(String shareUrl) {
    final uri = Uri.tryParse(shareUrl);
    return uri != null && uri.pathSegments.contains('folders');
  }

  @visibleForTesting
  bool get requiresOAuthForPrivateContent => true;
}
