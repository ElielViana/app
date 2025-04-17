// ignore_for_file: deprecated_member_use
import 'package:app/models/music.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

import 'add_song_modal.dart';
import 'edit_song_dialog.dart';
import 'search_bar.dart' as custom;
import 'song_list.dart';

class MusicToneHome extends StatefulWidget {
  final bool isDark;
  final Function(bool) onToggleTheme;

  const MusicToneHome({super.key, required this.isDark, required this.onToggleTheme});

  @override
  State<MusicToneHome> createState() => _MusicToneHomeState();
}

class _MusicToneHomeState extends State<MusicToneHome> {
  List<Music> _songs = [];
  List<String> _categories = [];
  String? _selectedCategory;
  String _searchTerm = '';
  File? _selectedImage;

  final _nameController = TextEditingController();
  final _toneController = TextEditingController();
  final _urlController = TextEditingController();
  final _categoryTextController = TextEditingController();
  final _searchController = TextEditingController();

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
    final category = _selectedCategory?.trim() ?? _categoryTextController.text.trim();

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
        _clearForm();
      });
      _saveSongs();
    }
  }

  void _clearForm() {
    _nameController.clear();
    _toneController.clear();
    _urlController.clear();
    _categoryTextController.clear();
    _selectedImage = null;
  }

  void _editSong(int index) {
    final song = _songs[index];
    showDialog(
      context: context,
      builder: (_) => EditSongDialog(
        song: song,
        onSave: (updatedSong) {
          setState(() {
            _songs[index] = updatedSong;
          });
          _saveSongs();
        },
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível abrir a URL')),
      );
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
        .map((e) => '${e.name} - ${e.tone}${e.url != null ? ' (${e.url})' : ''}')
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
        build: (context) => [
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
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => AddSongModal(
            categories: _categories,
            onAddSong: _addSong,
            onPickImage: _pickImage,
            selectedImage: _selectedImage,
            nameController: _nameController,
            toneController: _toneController,
            urlController: _urlController,
            categoryTextController: _categoryTextController,
            selectedCategory: _selectedCategory,
            onCategoryChanged: (value) => setState(() => _selectedCategory = value),
          ),
        ),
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
          custom.SearchBar(controller: _searchController),
          Expanded(
            child: categorized.isEmpty
                ? Center(child: Text('Nenhuma música cadastrada.'))
                : SongList(
                    categorized: categorized,
                    searchTerm: _searchTerm,
                    onEditSong: _editSong,
                    onDeleteSong: _removeSong,
                    onUrlTap: _launchUrl,
                  ),
          ),
        ],
      ),
    );
  }
}