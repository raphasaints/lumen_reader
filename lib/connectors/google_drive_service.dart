import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'google_drive_link.dart';

class GoogleDriveAuthClient extends http.BaseClient {
  GoogleDriveAuthClient(this.token, {Map<String, String> resourceKeys = const {}})
      : resourceKeys = Map<String, String>.from(resourceKeys);
  final String token;
  final Map<String, String> resourceKeys;
  final http.Client inner = http.Client();
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $token';
    if (resourceKeys.isNotEmpty) {
      request.headers['X-Goog-Drive-Resource-Keys'] = resourceKeys.entries
          .map((entry) => '${entry.key}/${entry.value}')
          .join(',');
    }
    return inner.send(request);
  }
  @override
  void close() { inner.close(); super.close(); }
}

class GoogleDriveEntry {
  const GoogleDriveEntry({required this.id, required this.name, required this.mimeType, this.size, this.webViewLink, this.resourceKey});
  final String id;
  final String name;
  final String mimeType;
  final String? size;
  final String? webViewLink;
  final String? resourceKey;
  bool get isFolder => mimeType == 'application/vnd.google-apps.folder';
  bool get isSupportedBook => const {'cbz','cbr','cb7','zip','rar','7z','epub','pdf','mobi','azw3','fb2','jpg','jpeg','png','webp','avif'}.contains(name.split('.').last.toLowerCase());
  factory GoogleDriveEntry.fromDriveFile(drive.File file) => GoogleDriveEntry(
    id: file.id ?? '', name: file.name ?? 'Arquivo sem nome',
    mimeType: file.mimeType ?? 'application/octet-stream',
    size: file.size?.toString(), webViewLink: file.webViewLink,
    resourceKey: file.resourceKey,
  );
}

class GoogleDriveService {
  final GoogleSignIn signInClient = GoogleSignIn(
    clientId: kIsWeb ? const String.fromEnvironment('GOOGLE_OAUTH_CLIENT_ID') : null,
    scopes: [drive.DriveApi.driveReadonlyScope],
  );
  drive.DriveApi? api;
  GoogleDriveAuthClient? client;

  bool get isSignedIn => api != null;

  Future<bool> signIn() async {
    final account = await signInClient.signIn();
    if (account == null) return false;
    final token = (await account.authentication).accessToken;
    if (token == null || token.isEmpty) {
      throw StateError('O Google não forneceu token. Verifique a configuração OAuth.');
    }
    client?.close();
    client = GoogleDriveAuthClient(token);
    api = drive.DriveApi(client!);
    return true;
  }

  Future<void> signOut() async {
    api = null; client?.close(); client = null;
    await signInClient.signOut();
  }

  Future<GoogleDriveEntry> getEntry(String fileId, {String? resourceKey}) async {
    _setResourceKeys({if (resourceKey != null) fileId: resourceKey});
    final file = await _requireApi().files.get(
      fileId,
      $fields: 'id,name,mimeType,size,webViewLink,resourceKey',
      supportsAllDrives: true,
    ) as drive.File;
    return GoogleDriveEntry.fromDriveFile(file);
  }

  Future<List<GoogleDriveEntry>> listFolder(String folderId, {String? resourceKey}) async {
    _setResourceKeys({if (resourceKey != null) folderId: resourceKey});
    final entries = <GoogleDriveEntry>[];
    String? pageToken;
    do {
      final response = await _requireApi().files.list(
        q: "'$folderId' in parents and trashed = false",
        pageSize: 100,
        pageToken: pageToken,
        orderBy: 'folder,name',
        $fields: 'nextPageToken,files(id,name,mimeType,size,webViewLink,resourceKey)',
        spaces: 'drive',
        includeItemsFromAllDrives: true,
        supportsAllDrives: true,
      );
      entries.addAll((response.files ?? <drive.File>[])
          .map(GoogleDriveEntry.fromDriveFile)
          .where((entry) => entry.id.isNotEmpty));
      pageToken = response.nextPageToken;
    } while (pageToken != null && pageToken.isNotEmpty);
    return entries;
  }

  Stream<List<int>> streamFile(String fileId, {String? resourceKey}) async* {
    _setResourceKeys({if (resourceKey != null) fileId: resourceKey});
    final media = await _requireApi().files.get(
      fileId, downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;
    yield* media.stream;
  }

  Future<Uint8List> downloadFile(String fileId, {String? resourceKey}) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in streamFile(fileId, resourceKey: resourceKey)) { builder.add(chunk); }
    return builder.takeBytes();
  }

  String? extractId(String sharedUrl) => GoogleDriveLink.parse(sharedUrl)?.id;

  void _setResourceKeys(Map<String, String> keys) {
    final current = client;
    if (current == null || keys.isEmpty) return;
    current.resourceKeys.addAll(keys);
  }

  drive.DriveApi _requireApi() => api ?? (throw StateError('Conecte sua conta Google.'));
}
