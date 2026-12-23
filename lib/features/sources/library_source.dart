import 'package:uuid/uuid.dart';

enum SourceKind {
  localFolder,
  opdsCatalog,
  websiteLink,
  directFileLink,
  googleDriveFolder,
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'uri': uri,
        'kind': kind.name,
        'enabled': enabled,
      };

  factory LibrarySource.fromJson(Map<String, dynamic> json) {
    final kindName = json['kind'] as String? ?? 'websiteLink';
    final kind = SourceKind.values.firstWhere(
      (value) => value.name == kindName,
      orElse: () => SourceKind.websiteLink,
    );
    return LibrarySource(
      id: json['id'] as String?,
      name: json['name'] as String? ?? 'Fonte',
      uri: json['uri'] as String? ?? '',
      kind: kind,
      enabled: json['enabled'] as bool? ?? true,
    );
  }
}
