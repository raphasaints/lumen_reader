/// Contract for independently maintained content-source connectors.
///
/// A connector describes one integration (OPDS, Google Drive, Komga, etc.).
/// Implementations must only access content the user is authorized to read.
abstract class SourceConnector {
  String get id;
  String get displayName;
  String get description;
  bool supports(String uri);
}

/// Metadata used by the connector manager and its future extension catalog.
class ConnectorDescriptor {
  const ConnectorDescriptor({
    required this.id,
    required this.name,
    required this.version,
    required this.description,
    required this.builtIn,
  });

  final String id;
  final String name;
  final String version;
  final String description;
  final bool builtIn;
}
