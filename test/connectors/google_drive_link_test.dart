import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_reader/connectors/google_drive_link.dart';

void main() {
  group('GoogleDriveLink.parse', () {
    test('accepts shared folder links including account path prefixes', () {
      final links = [
        'https://drive.google.com/drive/folders/FOLDER123',
        'https://drive.google.com/drive/u/0/folders/FOLDER123?usp=sharing',
      ];
      for (final url in links) {
        final parsed = GoogleDriveLink.parse(url);
        expect(parsed?.id, 'FOLDER123');
        expect(parsed?.isFolder, isTrue);
      }
    });

    test('accepts file links and open?id links', () {
      final links = [
        'https://drive.google.com/file/d/FILE123/view?usp=sharing',
        'https://drive.google.com/open?id=FILE123',
        'https://docs.google.com/document/d/FILE123/edit',
        'https://docs.google.com/spreadsheets/d/FILE123/edit',
        'https://docs.google.com/presentation/d/FILE123/edit',
      ];
      for (final url in links) {
        final parsed = GoogleDriveLink.parse(url);
        expect(parsed?.id, 'FILE123');
        expect(parsed?.isFolder, isFalse);
      }
    });

    test('accepts the user's shared manga folder link', () {
      final parsed = GoogleDriveLink.parse(
        'https://drive.google.com/drive/folders/1wE5ePfzZkIHa-RADBEpkB_FWAJowI2K6',
      );
      expect(parsed?.id, '1wE5ePfzZkIHa-RADBEpkB_FWAJowI2K6');
      expect(parsed?.isFolder, isTrue);
    });

    test('preserves resource keys for link-shared items', () {
      final parsed = GoogleDriveLink.parse(
        'https://drive.google.com/file/d/FILE123/view?resourcekey=KEY123',
      );
      expect(parsed?.id, 'FILE123');
      expect(parsed?.resourceKey, 'KEY123');
    });

    test('rejects unsupported hosts, insecure schemes and malformed links', () {
      final links = [
        'http://drive.google.com/file/d/FILE123/view',
        'https://example.com/file/d/FILE123/view',
        'https://drive.google.com/',
        'not a URL',
        'https://docs.google.com/document/d/',
      ];
      for (final url in links) {
        expect(GoogleDriveLink.parse(url), isNull, reason: url);
      }
    });
  });
}
