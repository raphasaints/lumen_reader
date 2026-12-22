import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'library_source.dart';

class SourcesScreen extends StatefulWidget {
  const SourcesScreen({super.key});

  @override
  State<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends State<SourcesScreen> {
  final List<LibrarySource> _sources = [];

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
  }

  Future<void> _addCatalog() async {
    final controller = TextEditingController();
    final uri = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar catálogo OPDS'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'URL do catálogo',
            hintText: 'https://exemplo.org/opds',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Adicionar'),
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
        const SnackBar(content: Text('Informe uma URL HTTP ou HTTPS válida.')),
      );
      return;
    }

    setState(() => _sources.add(LibrarySource(
      name: parsed.host,
      uri: uri,
      kind: SourceKind.opdsCatalog,
    )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fontes e diretórios')),
      floatingActionButton: PopupMenuButton<String>(
        tooltip: 'Adicionar fonte',
        icon: const Icon(Icons.add),
        onSelected: (value) {
          if (value == 'folder') {
            _addFolder();
          } else if (value == 'opds') {
            _addCatalog();
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'folder', child: Text('Pasta local')),
          PopupMenuItem(value: 'opds', child: Text('Catálogo OPDS')),
        ],
      ),
      body: _sources.isEmpty
          ? const Center(
              child: Text('Nenhuma fonte adicionada. Use + para começar.'),
            )
          : ListView.separated(
              itemCount: _sources.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final source = _sources[index];
                return ListTile(
                  leading: Icon(
                    source.kind == SourceKind.localFolder
                        ? Icons.folder
                        : Icons.rss_feed,
                  ),
                  title: Text(source.name),
                  subtitle: Text(
                    source.uri,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    tooltip: 'Remover fonte',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => setState(() => _sources.removeAt(index)),
                  ),
                );
              },
            ),
    );
  }
}
