enum BookFormat {
  unknown, cbz, cbr, cb7, pdf, epub, mobi, azw3, fb2, txt, image
}

class BookItem {
  const BookItem({
    required this.id,
    required this.title,
    required this.path,
    required this.format,
  });

  final String id;
  final String title;
  final String path;
  final BookFormat format;

  static BookFormat formatFromPath(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'cbz':
        return BookFormat.cbz;
      case 'cbr':
        return BookFormat.cbr;
      case 'cb7':
        return BookFormat.cb7;
      case 'pdf':
        return BookFormat.pdf;
      case 'epub':
        return BookFormat.epub;
      case 'mobi':
        return BookFormat.mobi;
      case 'azw3':
        return BookFormat.azw3;
      case 'fb2':
        return BookFormat.fb2;
      case 'txt':
        return BookFormat.txt;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'webp':
        return BookFormat.image;
      default:
        return BookFormat.unknown;
    }
  }
}
