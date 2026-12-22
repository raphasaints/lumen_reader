import 'package:flutter/material.dart';
import '../../core/book_item.dart';

class ReaderScreen extends StatelessWidget {
  const ReaderScreen({super.key, required this.item});

  final BookItem item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(item.title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.menu_book_outlined, size: 56),
              const SizedBox(height: 16),
              Text('Motor de leitura em implementação',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Arquivo: ${item.path}',
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text('Formato identificado: ${item.format.name.toUpperCase()}'),
            ],
          ),
        ),
      ),
    );
  }
}
