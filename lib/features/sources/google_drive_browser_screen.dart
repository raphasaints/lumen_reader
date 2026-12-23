import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../connectors/google_drive_service.dart';
import '../../connectors/google_drive_link.dart';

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
  String? pendingUrl;
  String? currentFolderResourceKey;

  @override
  void initState() {
    super.initState();
    pendingUrl = widget.sharedUrl;
    folderId = service.extractId(widget.sharedUrl ?? '');
  }

  bool _isFolderUrl(String url) =>
      GoogleDriveLink.parse(url)?.isFolder ?? false;

  Future<void> connect() async {
    setState(() { busy = true; error = null; });
    try {
      final connected = await service.signIn();
      if (!connected) {
        if (mounted) {
          setState(() => error =
              'O Google não concluiu a autorização. Verifique se você clicou em “Continuar”, se esta conta está cadastrada como testadora e tente novamente.');
        }
        return;
      }
      final url = pendingUrl ?? '';
      final parsedLink = GoogleDriveLink.parse(url);
      final id = parsedLink?.id;
      if (id == null) {
        await loadFolder('root');
      } else if (_isFolderUrl(url)) {
        await loadFolder(id, resourceKey: parsedLink?.resourceKey);
      } else {
        final entry = await service.getEntry(id, resourceKey: parsedLink?.resourceKey);
        if (entry.isFolder) {
          await loadFolder(id, resourceKey: entry.resourceKey);
        } else if (mounted) {
          setState(() {
            folderId = id;
            currentFolderResourceKey = entry.resourceKey;
            folderName = entry.name;
            entries..clear()..add(entry);
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => error = 'Não foi possível abrir o link do Drive. Confirme o compartilhamento e as permissões.\n$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> openLinkDialog() async {
    final controller = TextEditingController(text: pendingUrl ?? '');
    final url = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Importar por link do Google Drive'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Link compartilhado',
            hintText: 'https://drive.google.com/file/d/... ou /drive/folders/...',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: const Text('Abrir link')),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || url == null || url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' ||
        !['drive.google.com', 'docs.google.com'].contains(uri.host) ||
        service.extractId(url) == null) {
      setState(() => error = 'Cole um link válido de arquivo ou pasta do Google Drive.');
      return;
    }
    setState(() {
      pendingUrl = url;
      folderId = service.extractId(url);
      entries.clear();
      error = null;
    });
    if (service.isSignedIn) await connectToPendingLink();
  }

  Future<void> connectToPendingLink() async {
    final url = pendingUrl ?? '';
    final parsedLink = GoogleDriveLink.parse(url);
    final id = parsedLink?.id;
    if (id == null) return;
    setState(() { busy = true; error = null; });
    try {
      if (_isFolderUrl(url)) {
        await loadFolder(id, resourceKey: parsedLink?.resourceKey);
      } else {
        final entry = await service.getEntry(id, resourceKey: parsedLink?.resourceKey);
        if (entry.isFolder) {
          await loadFolder(id, resourceKey: entry.resourceKey);
        } else if (mounted) {
          setState(() {
            folderId = id;
            currentFolderResourceKey = entry.resourceKey;
            folderName = entry.name;
            entries..clear()..add(entry);
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => error = 'Não foi possível abrir esse link: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> loadFolder(String id, {String? resourceKey}) async {
    setState(() { busy = true; error = null; });
    try {
      final result = await service.listFolder(id, resourceKey: resourceKey);
      if (!mounted) return;
      setState(() {
        folderId = id;
        currentFolderResourceKey = resourceKey;
        folderName = id == 'root' ? 'Meu Drive' : 'Pasta compartilhada';
        entries..clear()..addAll(result);
      });
    } catch (e) {
      if (mounted) setState(() => error = 'Não foi possível listar esta pasta. Verifique o compartilhamento e as permissões.\n$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> download(GoogleDriveEntry entry) async {
    setState(() { busy = true; error = null; });
    try {
      final bytes = await service.downloadFile(entry.id, resourceKey: entry.resourceKey);
      final saved = await FilePicker.platform.saveFile(
        dialogTitle: 'Salvar ${entry.name}',
        fileName: entry.name,
        bytes: bytes,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(saved == null ? 'Salvamento cancelado.' : 'Arquivo exportado para: $saved')),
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
    appBar: AppBar(
      title: Text(folderName),
      actions: [
        IconButton(tooltip: 'Importar outro link do Google Drive', onPressed: openLinkDialog, icon: const Icon(Icons.link)),
        if (service.isSignedIn)
          IconButton(tooltip: 'Atualizar', onPressed: busy ? null : () => pendingUrl == null ? loadFolder(folderId ?? 'root', resourceKey: currentFolderResourceKey) : connectToPendingLink(), icon: const Icon(Icons.refresh)),
      ],
    ),
    body: busy
      ? const Center(child: CircularProgressIndicator())
      : error != null ? Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline, color: Colors.orange, size: 44),
            const SizedBox(height: 12),
            Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            if (!service.isSignedIn)
              FilledButton.icon(onPressed: connect, icon: const Icon(Icons.login), label: const Text('Tentar conectar novamente'))
            else
              OutlinedButton.icon(onPressed: connectToPendingLink, icon: const Icon(Icons.refresh), label: const Text('Tentar novamente')),
            TextButton.icon(onPressed: openLinkDialog, icon: const Icon(Icons.link), label: const Text('Alterar link do Drive')),
          ]),
        ))
      : !service.isSignedIn
      ? Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.add_to_drive, size: 60),
            const SizedBox(height: 16),
            Text('Conecte sua conta Google', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Importe por link uma pasta ou arquivo individual do Google Drive. Também é possível acessar conteúdo privado autorizado pela sua conta.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(onPressed: openLinkDialog, icon: const Icon(Icons.link), label: const Text('Colar link do Drive')),
            const SizedBox(height: 8),
            FilledButton.icon(onPressed: connect, icon: const Icon(Icons.login), label: const Text('Conectar conta Google')),
          ]),
        ))
      : entries.isEmpty ? const Center(child: Text('Nenhum arquivo encontrado. Use o botão de link para adicionar uma pasta ou arquivo.'))
      : ListView.separated(
          itemCount: entries.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final entry = entries[index];
            return ListTile(
              leading: Icon(entry.isFolder ? Icons.folder : entry.isSupportedBook ? Icons.menu_book : Icons.insert_drive_file_outlined),
              title: Text(entry.name),
              subtitle: Text(entry.isFolder ? 'Pasta' : entry.isSupportedBook ? 'Pronto para importar • ${entry.size ?? 'tamanho desconhecido'} bytes' : entry.mimeType),
              trailing: entry.isFolder ? const Icon(Icons.chevron_right) : entry.isSupportedBook ? IconButton(tooltip: 'Baixar', icon: const Icon(Icons.download), onPressed: busy ? null : () => download(entry)) : null,
              onTap: entry.isFolder
                  ? () => loadFolder(entry.id, resourceKey: entry.resourceKey)
                  : entry.isSupportedBook ? () => download(entry) : null,
            );
          },
        ),
    floatingActionButton: service.isSignedIn ? FloatingActionButton.extended(onPressed: openLinkDialog, icon: const Icon(Icons.add_link), label: const Text('Importar link')) : null,
  );
}
