class GoogleDriveLink {
  const GoogleDriveLink({
    required this.id,
    required this.isFolder,
    this.resourceKey,
  });

  final String id;
  final bool isFolder;
  final String? resourceKey;

  static GoogleDriveLink? parse(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        uri.scheme != 'https' ||
        !const {'drive.google.com', 'docs.google.com'}.contains(uri.host.toLowerCase())) {
      return null;
    }

    final segments = uri.pathSegments;
    String? id;
    var isFolder = false;

    for (var i = 0; i < segments.length - 1; i++) {
      final marker = segments[i].toLowerCase();
      if (marker == 'folders') {
        id = segments[i + 1];
        isFolder = true;
        break;
      }
      if (const {'d', 'file'}.contains(marker)) {
        id = segments[i + 1];
        break;
      }
    }

    id ??= uri.queryParameters['id'];
    if (id == null || id.trim().isEmpty || id.contains('/')) return null;

    final resourceKey = uri.queryParameters['resourcekey'] ??
        uri.queryParameters['resourceKey'];

    return GoogleDriveLink(
      id: id,
      isFolder: isFolder,
      resourceKey: resourceKey?.isNotEmpty == true ? resourceKey : null,
    );
  }
}
