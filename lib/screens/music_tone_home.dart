// ignore_for_file: deprecated_member_use
import 'package:app/models/music.dart';
import 'package:app/widgets/music_tile.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class MusicToneHome extends StatefulWidget {
  final bool isDark;
  final Function(bool) onToggleTheme;

  const MusicToneHome({super.key, required this.isDark, required this.onToggleTheme});

  @override
  State<MusicToneHome> createState() => _MusicToneHomeState();
}

class _MusicToneHomeState extends State<MusicToneHome> {
  List<Music> _songs = [];

  final _nameController = TextEditingController();
  final _toneController = TextEditingController();
  final _urlController = TextEditingController();
  final _categoryController = TextEditingController();
  File? _selectedImage;

  List<String> _categories = [];
  String? _selectedCategory;
  final _categoryTextController =
      TextEditingController(); // Para nova categoria

  Future<void> _loadCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('categories') ?? [];
    setState(() {
      _categories = saved;
    });
  }

  Future<void> _saveCategories() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('categories', _categories);
  }

  final _searchController = TextEditingController();
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    _loadSongs();
    _loadCategories();
    _searchController.addListener(() {
      setState(() {
        _searchTerm = _searchController.text.toLowerCase();
      });
    });
  }

  void _showAddSongModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (context) => Padding(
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
                  if (_selectedImage != null)
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(_selectedImage!, height: 100),
                      ),
                    ),
                  SizedBox(height: 12),
                  ElevatedButton.icon(
                    icon: Icon(Icons.photo),
                    label: Text('Selecionar Imagem'),
                    onPressed: _pickImage,
                  ),
                  SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Nome da Música',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value:
                        _toneController.text.isNotEmpty
                            ? _toneController.text
                            : null,
                    items:
                        [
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
                      if (value != null) _toneController.text = value;
                    },
                  ),
                  SizedBox(height: 16),
                  TextField(
                    controller: _urlController,
                    decoration: InputDecoration(
                      labelText: 'URL (opcional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value:
                        _categories.contains(_selectedCategory)
                            ? _selectedCategory
                            : null,
                    items:
                        _categories
                            .map(
                              (cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value;
                        _categoryTextController.clear();
                      });
                    },
                    decoration: InputDecoration(
                      labelText: 'Categoria (selecione ou crie nova)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _categoryTextController,
                    decoration: InputDecoration(
                      labelText: 'Nova Categoria (caso não esteja na lista)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (text) {
                      _selectedCategory = null;
                    },
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _addSong();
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
          ),
    );
  }

  Future<void> _loadSongs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('songs');
    if (data != null) {
      setState(() {
        _songs = Music.decode(data);
      });
    }
  }

  Future<void> _saveSongs() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('songs', Music.encode(_songs));
  }

  void _addSong() {
    final name = _nameController.text.trim();
    final tone = _toneController.text.trim();
    final url = _urlController.text.trim();
    

    final category =
        _selectedCategory?.trim() ?? _categoryTextController.text.trim();

    if (category.isNotEmpty && !_categories.contains(category)) {
      _categories.add(category);
      _saveCategories();
    }

    if (name.isNotEmpty && tone.isNotEmpty && category.isNotEmpty) {
      setState(() {
        _songs.add(
          Music(
            name: name,
            tone: tone,
            url: url.isNotEmpty ? url : null,
            category: category,
            imagePath: _selectedImage?.path,
          ),
        );
        _nameController.clear();
        _toneController.clear();
        _urlController.clear();
        _categoryController.clear();
        _selectedImage = null;
      });
      _saveSongs();
    }
  }

  void _editSong(int index) {
    final song = _songs[index];
    final nameController = TextEditingController(text: song.name);
    final toneController = TextEditingController(text: song.tone);
    final urlController = TextEditingController(text: song.url ?? '');
    final categoryController = TextEditingController(text: song.category);

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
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
                  setState(() {
                    _songs[index] = Music(
                      name: nameController.text.trim(),
                      tone: toneController.text.trim(),
                      url:
                          urlController.text.trim().isNotEmpty
                              ? urlController.text.trim()
                              : null,
                      category: categoryController.text.trim(),
                      imagePath: song.imagePath,
                    );
                  });
                  _saveSongs();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
    );
  }

  void _removeSong(int index) {
    setState(() {
      _songs.removeAt(index);
    });
    _saveSongs();
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Não foi possível abrir a URL')));
    }
  }

  void _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  void _shareSongs() {
    final songTexts = _songs
        .map(
          (e) => '${e.name} - ${e.tone}${e.url != null ? ' (${e.url})' : ''}',
        )
        .join('\n');
    Share.share(songTexts);
  }

  void _exportToPDF() async {
    final pdf = pw.Document();
    final Map<String, List<Music>> categorized = {};
    for (var song in _songs) {
      categorized.putIfAbsent(song.category, () => []).add(song);
    }

    

    pdf.addPage(
      pw.MultiPage(
        build:
            (context) => [
              pw.Center(
                child: pw.Text(
                  'Repertório Musical',
                  style: pw.TextStyle(fontSize: 24),
                ),
              ),
              pw.SizedBox(height: 16),
              ...categorized.entries.map((entry) {
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(entry.key, style: pw.TextStyle(fontSize: 18)),
                    ...entry.value.map(
                      (song) => pw.Text(
                        '${song.name} - ${song.tone}${song.url != null ? ' (${song.url})' : ''}',
                      ),
                    ),
                    pw.SizedBox(height: 10),
                  ],
                );
              }).toList(),
            ],
      ),
    );
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, List<Music>> categorized = {};
    for (var song in _songs) {
      categorized.putIfAbsent(song.category, () => []).add(song);
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.greenAccent.withOpacity(0.8),
        onPressed: () => _showAddSongModal(context),
        child: Icon(Icons.add),
      ),
      appBar: AppBar(
        title: Text('Repertório Musical'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.onToggleTheme(!widget.isDark),
          ),
          IconButton(
            icon: Icon(Icons.picture_as_pdf),
            onPressed: _songs.isEmpty ? null : _exportToPDF,
          ),
          IconButton(
            icon: Icon(Icons.share),
            onPressed: _songs.isEmpty ? null : _shareSongs,
          ),
        ],
      ),
      body: Column(
        children: [
         Padding(
  padding: const EdgeInsets.all(12.0),
  child: TextField(
    controller: _searchController,
    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
    decoration: InputDecoration(
      hintText: 'Pesquisar por categoria...',
      hintStyle: TextStyle(color: Colors.white70),
      prefixIcon: Icon(Icons.search, color: Colors.greenAccent),
      filled: true,
      fillColor: Colors.black.withOpacity(0.1),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.greenAccent.withOpacity(0.3), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.greenAccent, width: 2),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    ),
  ),
),
          Expanded(
            child:
                categorized.isEmpty
                    ? Center(child: Text('Nenhuma música cadastrada.'))
                    : ListView(
                      children:
                          categorized.entries
                              .where(
                                (entry) => entry.key.toLowerCase().contains(
                                  _searchTerm,
                                ),
                              )
                              .map((entry) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                    horizontal: 10,
                                  ),
                                  child: ExpansionTile(
                                    collapsedTextColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    collapsedShape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    tilePadding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    collapsedBackgroundColor: widget.isDark
                ? Colors.greenAccent.withOpacity(0.05)
                : Colors.greenAccent,
                                    backgroundColor: widget.isDark
                ? Colors.greenAccent.withOpacity(0.05)
                : Colors.greenAccent.withOpacity(0.1)
                                        .withOpacity(0.5),
                                    textColor:
                                        Theme.of(context).colorScheme.onSurface,
                                    iconColor:
                                        Theme.of(context).colorScheme.primary,
                                    collapsedIconColor: Colors.white,
                                    title: Text(
                                      entry.key,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    children:
                                        entry.value.map((song) {
                                          final index = _songs.indexOf(song);
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            child: MusicTile(
                                              song: song,
                                              onEdit: () => _editSong(index),
                                              onDelete:
                                                  () => _removeSong(index),
                                              onUrlTap:
                                                  song.url != null
                                                      ? () =>
                                                          _launchUrl(song.url!)
                                                      : null,
                                            ),
                                          );
                                        }).toList(),
                                  ),
                                );
                              })
                              .toList(),
                    ),
          ),
        ],
      ),
    );
  }
}