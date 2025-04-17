import 'package:flutter/material.dart';
import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../models/music.dart';

class MusicTile extends StatelessWidget {
  final Music song;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onUrlTap;

  const MusicTile({
    super.key,
    required this.song,
    required this.onEdit,
    required this.onDelete,
    this.onUrlTap,
  });

  void _exportSongAsPDF(BuildContext context) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Nome: ${song.name}', style: pw.TextStyle(fontSize: 18)),
            pw.Text('Tom: ${song.tone}', style: pw.TextStyle(fontSize: 16)),
            pw.Text('Categoria: ${song.category}', style: pw.TextStyle(fontSize: 16)),
            if (song.url != null) pw.Text('URL: ${song.url}'),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  void _shareSongOnWhatsApp() {
    final text = '${song.name} - ${song.tone}'
        '${song.url != null ? ' (${song.url})' : ''}\nCategoria: ${song.category}';
    Share.share(text);
  }

  void _showOptionsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.picture_as_pdf),
              title: Text('Exportar como PDF'),
              onTap: () {
                Navigator.pop(context);
                _exportSongAsPDF(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.share),
              title: Text('Compartilhar no WhatsApp'),
              onTap: () {
                Navigator.pop(context);
                _shareSongOnWhatsApp(); 
              },
            ),
          ],
        ),
      ),
    );
  }

@override
Widget build(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final textColor = isDark ? Colors.white : Colors.black87;

  return InkWell(
    onLongPress: () => _showOptionsModal(context),
    borderRadius: BorderRadius.circular(16),
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.greenAccent.withOpacity(0.3),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.greenAccent.withOpacity(0.05)
                : Colors.greenAccent.withOpacity(0.1),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nome da música + ações
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  song.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => onEdit(),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Tom: ${song.tone}',
            style: TextStyle(fontSize: 15, color: textColor.withOpacity(0.9)),
          ),
          if (song.url != null) ...[
            SizedBox(height: 6),
            GestureDetector(
              onTap: onUrlTap,
              child: Text(
                song.url!,
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 14,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
          if (song.imagePath != null) ...[
            SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(song.imagePath!),
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
}