import 'package:uuid/uuid.dart';

enum SourceKind {
  localFolder,
  opdsCatalog,
  websiteLink,
  directFileLink,
  remoteWebDav,
}

class LibrarySource {
  LibrarySource({
    required this.name,
    required this.uri,
    required this.kind,
    String? id,
    this.enabled = true,
  }) : id = id ?? const Uuid().v4();

  final String id;
  final String name;
  final String uri;
  final SourceKind kind;
  final bool enabled;
}
