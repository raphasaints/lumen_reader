import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

class GoogleDriveAuthClient extends http.BaseClient {
  GoogleDriveAuthClient(this.token);
  final String token;
  final http.Client inner = http.Client();
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $token';
    return inner.send(request);
  }
  @override
  void close() { inner.close(); super.close(); }
}

class GoogleDriveEntry {
  const GoogleDriveEntry({required this.id, required this.name, required this.mimeType, this.size, this.webViewLink});
  final String id;
  final String name;
  final String mimeType;
  final String? size;
  final String? webViewLink;
  bool get isFolder => mimeType == 'application/vnd.google-apps.folder';
  bool get isSupportedBook => const {'cbz','cbr','cb7','zip','rar','7z','epub','pdf','mobi','azw3','fb2','jpg','jpeg','png','webp','avif'}.contains(name.split('.').last.toLowerCase());
  factory GoogleDriveEntry.fromDriveFile(drive.File file) => GoogleDriveEntry(
    id: file.id ?? '', name: file.name ?? 'Arquivo sem nome',
    mimeType: file.mimeType ?? 'application/octet-stream',
    size: file.size?.toString(), webViewLink: file.webViewLink,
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

  Future<GoogleDriveEntry> getEntry(String fileId) async {
    final file = await _requireApi().files.get(
      fileId,
      $fields: 'id,name,mimeType,size,webViewLink',
      supportsAllDrives: true,
    ) as drive.File;
    return GoogleDriveEntry.fromDriveFile(file);
  }

  Future<List<GoogleDriveEntry>> listFolder(String folderId) async {
    final response = await _requireApi().files.list(
      q: "'$folderId' in parents and trashed = false",
      pageSize: 100, orderBy: 'folder,name',
      $fields: 'nextPageToken,files(id,name,mimeType,size,webViewLink)',
      spaces: 'drive',
      includeItemsFromAllDrives: true,
      supportsAllDrives: true,
    );
    return (response.files ?? <drive.File>[])
        .map(GoogleDriveEntry.fromDriveFile)
        .where((entry) => entry.id.isNotEmpty).toList();
  }

  Stream<List<int>> streamFile(String fileId) async* {
    final media = await _requireApi().files.get(
      fileId, downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;
    yield* media.stream;
  }

  Future<Uint8List> downloadFile(String fileId) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in streamFile(fileId)) { builder.add(chunk); }
    return builder.takeBytes();
  }

  String? extractId(String sharedUrl) {
    final uri = Uri.tryParse(sharedUrl);
    if (uri == null) return null;
    final segments = uri.pathSegments;
    for (var i = 0; i < segments.length - 1; i++) {
      if (['folders','d','file'].contains(segments[i])) return segments[i + 1];
    }
    return uri.queryParameters['id'];
  }

  drive.DriveApi _requireApi() => api ?? (throw StateError('Conecte sua conta Google.'));
}
