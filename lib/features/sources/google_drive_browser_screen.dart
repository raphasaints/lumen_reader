import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../connectors/google_drive_service.dart';

class GoogleDriveBrowserScreen extends StatefulWidget {
  const GoogleDriveBrowserScreen({super.key, this.sharedUrl});
  final String? sharedUrl;
  @override
  State<GoogleDriveBrowserScreen> createState() => _GoogleDriveBrowserScreenState();
}

class _GoogleDriveBrowserScreenState extends State<GoogleDriveBrowserScreen> {
  final GoogleDriveService service = GoogleDriveService();
  final List<GoogleDriveEntry> entries = [];
  bool busy = false;
  String? folderId;
  String? error;
  String folderName = 'Google Drive';

  @override
  void initState() {
    super.initState();
    folderId = service.extractId(widget.sharedUrl ?? '');
  }

  Future<void> connect() async {
    setState(() { busy = true; error = null; });
    try {
      final connected = await service.signIn();
      if (connected) await loadFolder(folderId ?? 'root');
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> loadFolder(String id) async {
    setState(() { busy = true; error = null; });
    try {
      final result = await service.listFolder(id);
      if (!mounted) return;
      setState(() {
        folderId = id;
        folderName = id == 'root' ? 'Meu Drive' : 'Pasta compartilhada';
        entries..clear()..addAll(result);
      });
    } catch (e) {
      if (mounted) setState(() => error = 'Não foi possível listar esta pasta. Verifique a permissão da conta e se o link é válido.\n$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> download(GoogleDriveEntry entry) async {
    setState(() { busy = true; error = null; });
    try {
      final bytes = await service.downloadFile(entry.id);
      final saved = await FilePicker.platform.saveFile(
        dialogTitle: 'Salvar ${entry.name}',
        fileName: entry.name,
        bytes: bytes,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(saved == null ? 'Salvamento cancelado.' : 'Arquivo salvo: $saved')),
      );
    } catch (e) {
      if (mounted) setState(() => error = 'Falha ao baixar ${entry.name}: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    service.signOut();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(folderName)),
    body: !service.isSignedIn
      ? Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.add_to_drive, size: 60),
            const SizedBox(height: 16),
            Text('Conecte sua conta Google', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Acesse pastas públicas compartilhadas e arquivos privados aos quais sua conta tem permissão.', textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(onPressed: busy ? null : connect, icon: const Icon(Icons.login), label: const Text('Conectar Google Drive')),
          ]),
        ))
      : busy ? const Center(child: CircularProgressIndicator())
      : error != null ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(error!, textAlign: TextAlign.center)))
      : entries.isEmpty ? const Center(child: Text('Nenhum arquivo encontrado nesta pasta.'))
      : ListView.separated(
          itemCount: entries.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final entry = entries[index];
            return ListTile(
              leading: Icon(entry.isFolder ? Icons.folder : entry.isSupportedBook ? Icons.menu_book : Icons.insert_drive_file_outlined),
              title: Text(entry.name),
              subtitle: Text(entry.isFolder ? 'Pasta' : entry.isSupportedBook ? 'Arquivo compatível • ${entry.size ?? 'tamanho desconhecido'} bytes' : entry.mimeType),
              trailing: entry.isFolder ? const Icon(Icons.chevron_right) : entry.isSupportedBook ? IconButton(tooltip: 'Baixar', icon: const Icon(Icons.download), onPressed: busy ? null : () => download(entry)) : null,
              onTap: entry.isFolder ? () => loadFolder(entry.id) : entry.isSupportedBook ? () => download(entry) : null,
            );
          },
        ),
    floatingActionButton: service.isSignedIn ? FloatingActionButton(onPressed: busy ? null : () => loadFolder(folderId ?? 'root'), child: const Icon(Icons.refresh)) : null,
  );
}
