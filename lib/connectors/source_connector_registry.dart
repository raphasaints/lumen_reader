import 'google_drive_connector.dart';
import 'source_connector.dart';

/// Registry of built-in and user-installed source connectors.
///
/// Future third-party connectors should be isolated behind this contract;
/// do not execute downloaded native code or scripts with unrestricted access.
class SourceConnectorRegistry {
  SourceConnectorRegistry()
      : _connectors = <SourceConnector>[
          GoogleDriveConnector(),
        ];

  final List<SourceConnector> _connectors;

  List<SourceConnector> get all => List.unmodifiable(_connectors);

  SourceConnector? findById(String id) {
    for (final connector in _connectors) {
      if (connector.id == id) return connector;
    }
    return null;
  }

  SourceConnector? findForUri(String uri) {
    for (final connector in _connectors) {
      if (connector.supports(uri)) return connector;
    }
    return null;
  }
}
