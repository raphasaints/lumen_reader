import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'library_source.dart';
import '../../connectors/google_drive_connector.dart';
import 'google_drive_browser_screen.dart';

class SourcesScreen extends StatefulWidget {
  const SourcesScreen({super.key});

  @override
  State<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends State<SourcesScreen> {
  static const _storageKey = 'lumen_reader_sources_v1';
  final List<LibrarySource> _sources = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSources();
  }

  Future<void> _loadSources() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _sources
          ..clear()
          ..addAll(decoded.map((item) =>
              LibrarySource.fromJson(item as Map<String, dynamic>)));
      } catch (_) {
        // Ignore invalid older data rather than preventing the screen from opening.
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _persistSources() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(_sources.map((source) => source.toJson()).toList()),
    );
  }

  Future<void> _addFolder() async {
    final path = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Selecione uma pasta da biblioteca',
    );
    if (!mounted || path == null) return;
    final segments = path.split(RegExp(r'[/\\\\]')).where((part) => part.isNotEmpty);
    setState(() => _sources.add(LibrarySource(
      name: segments.isEmpty ? path : segments.last,
      uri: path,
      kind: SourceKind.localFolder,
    )));
    await _persistSources();
  }

  Future<void> _addUrlSource({
    required String title,
    required String label,
    required String hint,
    required SourceKind kind,
  }) async {
    final controller = TextEditingController();
    final uri = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(labelText: label, hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Adicionar link'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || uri == null || uri.isEmpty) return;

    final parsed = Uri.tryParse(uri);
    if (parsed == null ||
        !parsed.hasScheme ||
        !['http', 'https'].contains(parsed.scheme) ||
        parsed.host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe um endereço HTTP ou HTTPS válido.')),
      );
      return;
    }

    if (kind == SourceKind.googleDriveFolder &&
        !GoogleDriveConnector().supports(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe um link válido do Google Drive.')),
      );
      return;
    }

    final name = kind == SourceKind.directFileLink
        ? (parsed.pathSegments.isNotEmpty
            ? parsed.pathSegments.last
            : parsed.host)
        : parsed.host;

    setState(() => _sources.add(LibrarySource(
      name: name,
      uri: uri,
      kind: kind,
    )));
    await _persistSources();
  }

  Future<void> _showLinkOptions() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Adicionar conteúdo por link'),
        children: [
          SimpleDialogOption(onPressed: () => Navigator.pop(dialogContext, 'drive'), child: const ListTile(leading: Icon(Icons.cloud_queue), title: Text('Google Drive'), subtitle: Text('Arquivo ou pasta compartilhada'))),
          SimpleDialogOption(onPressed: () => Navigator.pop(dialogContext, 'file'), child: const ListTile(leading: Icon(Icons.insert_drive_file_outlined), title: Text('Link direto de arquivo'), subtitle: Text('CBZ, CBR, EPUB, PDF e outros'))),
          SimpleDialogOption(onPressed: () => Navigator.pop(dialogContext, 'website'), child: const ListTile(leading: Icon(Icons.public), title: Text('Site ou repositório'), subtitle: Text('Diretório ou catálogo online'))),
          SimpleDialogOption(onPressed: () => Navigator.pop(dialogContext, 'opds'), child: const ListTile(leading: Icon(Icons.rss_feed), title: Text('Catálogo OPDS'))),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'drive': await _addGoogleDrive(); break;
      case 'file': await _addDirectFile(); break;
      case 'website': await _addWebsite(); break;
      case 'opds': await _addCatalog(); break;
    }
  }

  Future<void> _addCatalog() => _addUrlSource(
        title: 'Adicionar catálogo OPDS',
        label: 'URL do catálogo',
        hint: 'https://servidor.exemplo/opds/v1.2/catalog',
        kind: SourceKind.opdsCatalog,
      );

  Future<void> _addWebsite() => _addUrlSource(
        title: 'Adicionar site ou repositório',
        label: 'Endereço do site',
        hint: 'https://exemplo.org/quadrinhos',
        kind: SourceKind.websiteLink,
      );

  Future<void> _addGoogleDrive() => _addUrlSource(
        title: 'Conectar pasta ou arquivo do Google Drive',
        label: 'Link compartilhado do Drive',
        hint: 'https://drive.google.com/drive/folders/ID_DA_PASTA',
        kind: SourceKind.googleDriveFolder,
      );

  Future<void> _addDirectFile() => _addUrlSource(
        title: 'Adicionar link direto de arquivo',
        label: 'URL do arquivo',
        hint: 'https://servidor.exemplo/obra.cbz',
        kind: SourceKind.directFileLink,
      );

  Future<void> _openDrive(LibrarySource source) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => GoogleDriveBrowserScreen(sharedUrl: source.uri),
    ));
  }

  Future<void> _openSource(LibrarySource source) async {
    final uri = Uri.tryParse(source.uri);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir este endereço.')),
      );
    }
  }

  IconData _iconFor(SourceKind kind) {
    switch (kind) {
      case SourceKind.localFolder:
        return Icons.folder;
      case SourceKind.opdsCatalog:
        return Icons.rss_feed;
      case SourceKind.websiteLink:
        return Icons.public;
      case SourceKind.directFileLink:
        return Icons.insert_drive_file_outlined;
      case SourceKind.googleDriveFolder:
        return Icons.cloud_queue;
      case SourceKind.remoteWebDav:
        return Icons.cloud_outlined;
    }
  }

  String _labelFor(SourceKind kind) {
    switch (kind) {
      case SourceKind.localFolder:
        return 'Pasta local';
      case SourceKind.opdsCatalog:
        return 'Catálogo OPDS';
      case SourceKind.websiteLink:
        return 'Site / repositório';
      case SourceKind.directFileLink:
        return 'Link direto de arquivo';
      case SourceKind.googleDriveFolder:
        return 'Conector Google Drive';
      case SourceKind.remoteWebDav:
        return 'WebDAV';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fontes e diretórios'),
        actions: [IconButton(tooltip: 'Importar por link', onPressed: _showLinkOptions, icon: const Icon(Icons.link))],
      ),
      floatingActionButton: PopupMenuButton<String>(
        tooltip: 'Adicionar fonte',
        icon: const Icon(Icons.add),
        onSelected: (value) {
          switch (value) {
            case 'folder':
              _addFolder();
              break;
            case 'opds':
              _addCatalog();
              break;
            case 'website':
              _addWebsite();
              break;
            case 'file':
              _addDirectFile();
              break;
            case 'drive':
              _addGoogleDrive();
              break;
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'folder', child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.folder_outlined),
            title: Text('Pasta local'),
          )),
          PopupMenuItem(value: 'opds', child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.rss_feed),
            title: Text('Catálogo OPDS'),
          )),
          PopupMenuItem(value: 'website', child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.public),
            title: Text('Site ou repositório por link'),
          )),
          PopupMenuItem(value: 'drive', child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.cloud_queue),
            title: Text('Google Drive — pasta compartilhada'),
          )),
          PopupMenuItem(value: 'file', child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.insert_drive_file_outlined),
            title: Text('Link direto CBZ / CBR / EPUB / PDF'),
          )),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _sources.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Nenhuma fonte adicionada. Use + para conectar pastas, catálogos OPDS, sites, links diretos e Google Drive.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.separated(
                  itemCount: _sources.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final source = _sources[index];
                    return ListTile(
                      leading: Icon(_iconFor(source.kind)),
                      title: Text(source.name),
                      subtitle: Text(
                        '${_labelFor(source.kind)} • ${source.uri}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: source.kind == SourceKind.localFolder
                          ? null
                          : source.kind == SourceKind.googleDriveFolder
                              ? () => _openDrive(source)
                              : () => _openSource(source),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (source.kind == SourceKind.googleDriveFolder)
                            IconButton(
                              tooltip: 'Navegar no Google Drive',
                              icon: const Icon(Icons.cloud_download_outlined),
                              onPressed: () => _openDrive(source),
                            ),
                          if (source.kind != SourceKind.localFolder && source.kind != SourceKind.googleDriveFolder)
                            IconButton(
                              tooltip: 'Abrir link',
                              icon: const Icon(Icons.open_in_new),
                              onPressed: () => _openSource(source),
                            ),
                          IconButton(
                            tooltip: 'Remover fonte',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              setState(() => _sources.removeAt(index));
                              await _persistSources();
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
