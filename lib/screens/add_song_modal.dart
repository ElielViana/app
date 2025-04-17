import 'package:flutter/material.dart';
import 'dart:io';

class AddSongModal extends StatelessWidget {
  final List<String> categories;
  final VoidCallback onAddSong;
  final VoidCallback onPickImage;
  final File? selectedImage;
  final TextEditingController nameController;
  final TextEditingController toneController;
  final TextEditingController urlController;
  final TextEditingController categoryTextController;
  final String? selectedCategory;
  final ValueChanged<String?> onCategoryChanged;

  const AddSongModal({
    super.key,
    required this.categories,
    required this.onAddSong,
    required this.onPickImage,
    required this.selectedImage,
    required this.nameController,
    required this.toneController,
    required this.urlController,
    required this.categoryTextController,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 16,
        left: 16,
        right: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            if (selectedImage != null)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(selectedImage!, height: 100),
                ),
              ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              icon: Icon(Icons.photo),
              label: Text('Selecionar Imagem'),
              onPressed: onPickImage,
            ),
            SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Nome da Música',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: toneController.text.isNotEmpty ? toneController.text : null,
              items: [
                'C',
                'C7',
                'C#',
                'C#m',
                'Cm',
                'D',
                'D7',
                'D#',
                'D#m',
                'Dm',
                'E',
                'E7',
                'Em',
                'F',
                'F7',
                'F#',
                'F#m',
                'Fm',
                'G',
                'G7',
                'G#',
                'G#m',
                'Gm',
                'A',
                'A7',
                'A#',
                'A#m',
                'Am',
                'B',
                'B7',
                'Bm',
              ]
                  .map(
                    (tone) => DropdownMenuItem(
                      value: tone,
                      child: Text(tone),
                    ),
                  )
                  .toList(),
              decoration: InputDecoration(
                labelText: 'Tom',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                if (value != null) toneController.text = value;
              },
            ),
            SizedBox(height: 16),
            TextField(
              controller: urlController,
              decoration: InputDecoration(
                labelText: 'URL (opcional)',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: categories.contains(selectedCategory) ? selectedCategory : null,
              items: categories
                  .map(
                    (cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(cat),
                    ),
                  )
                  .toList(),
              onChanged: onCategoryChanged,
              decoration: InputDecoration(
                labelText: 'Categoria (selecione ou crie nova)',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: categoryTextController,
              decoration: InputDecoration(
                labelText: 'Nova Categoria (caso não esteja na lista)',
                border: OutlineInputBorder(),
              ),
              onChanged: (text) {
                onCategoryChanged(null);
              },
            ),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  onAddSong();
                  Navigator.pop(context);
                },
                icon: Icon(Icons.check),
                label: Text('Salvar Música'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  textStyle: TextStyle(fontSize: 16),
                ),
              ),
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}