import 'package:flutter/material.dart';
import 'package:app/models/music.dart';
import 'package:flutter/services.dart';

class EditSongDialog extends StatelessWidget {
  final Music song;
  final ValueChanged<Music> onSave;

  const EditSongDialog({
    super.key,
    required this.song,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final nameController = TextEditingController(text: song.name);
    final toneController = TextEditingController(text: song.tone);
    final urlController = TextEditingController(text: song.url ?? '');
    final categoryController = TextEditingController(text: song.category);

    return AlertDialog(
      title: Text('Editar Música'),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Nome'),
            ),
            TextField(
              controller: toneController,
              decoration: InputDecoration(labelText: 'Tom'),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: urlController,
                    decoration: InputDecoration(labelText: 'URL'),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.copy),
                  tooltip: 'Copiar URL',
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: urlController.text),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('URL copiada!')),
                    );
                  },
                ),
              ],
            ),
            TextField(
              controller: categoryController,
              decoration: InputDecoration(labelText: 'Categoria'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          child: Text('Cancelar'),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          child: Text('Salvar'),
          onPressed: () {
            onSave(
              Music(
                name: nameController.text.trim(),
                tone: toneController.text.trim(),
                url: urlController.text.trim().isNotEmpty
                    ? urlController.text.trim()
                    : null,
                category: categoryController.text.trim(),
                imagePath: song.imagePath,
              ),
            );
            Navigator.pop(context);
          },
        ),
      ],
    );
  }
}