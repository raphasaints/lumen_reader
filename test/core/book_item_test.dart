import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_reader/core/book_item.dart';

void main() {
  group('BookItem.formatFromPath', () {
    test('detects comic and ebook formats case-insensitively', () {
      expect(BookItem.formatFromPath('Batman.CBZ'), BookFormat.cbz);
      expect(BookItem.formatFromPath('manga.cbr'), BookFormat.cbr);
      expect(BookItem.formatFromPath('novel.EPUB'), BookFormat.epub);
      expect(BookItem.formatFromPath('scan.PDF'), BookFormat.pdf);
    });

    test('detects supported image formats', () {
      expect(BookItem.formatFromPath('page.jpg'), BookFormat.image);
      expect(BookItem.formatFromPath('page.webp'), BookFormat.image);
    });

    test('returns unknown for unsupported extensions', () {
      expect(BookItem.formatFromPath('archive.rar'), BookFormat.unknown);
      expect(BookItem.formatFromPath('no-extension'), BookFormat.unknown);
    });
  });
}
