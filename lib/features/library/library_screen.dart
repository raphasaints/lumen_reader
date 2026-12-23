import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/book_item.dart';
import '../reader/reader_screen.dart';
import '../sources/sources_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final List<BookItem> _items = [];

  Future<void> _importFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
      withData: false,
    );
    if (!mounted || result == null) return;

    final added = result.files
        .where((file) => file.path != null)
        .map((file) => BookItem(
              id: file.path!,
              title: file.name.replaceAll(RegExp(r'\\.[^.]+$'), ''),
              path: file.path!,
              format: BookItem.formatFromPath(file.path!),
            ))
        .toList();

    setState(() => _items.addAll(added));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lumen Reader'),
        actions: [
          IconButton(
            tooltip: 'Importar por link',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SourcesScreen())),
            icon: const Icon(Icons.link),
          ),
          IconButton(
            tooltip: 'Fontes e diretórios',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SourcesScreen()),
            ),
            icon: const Icon(Icons.folder_special_outlined),
          ),
          IconButton(
            tooltip: 'Importar arquivos',
            onPressed: _importFiles,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _items.isEmpty
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_stories_outlined, size: 64),
                    const SizedBox(height: 16),
                    Text('Sua biblioteca começa aqui',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    const Text(
                      'Importe HQs, mangás, PDFs e livros digitais para organizar sua coleção.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _importFiles,
                      icon: const Icon(Icons.folder_open),
                      label: const Text('Importar arquivos'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SourcesScreen())),
                      icon: const Icon(Icons.link),
                      label: const Text('Importar por link / Google Drive'),
                    ),
                  ],
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisExtent: 150,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ReaderScreen(item: item),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.menu_book_outlined, size: 30),
                          const Spacer(),
                          Text(item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(item.format.name.toUpperCase(),
                              style: Theme.of(context).textTheme.labelSmall),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
