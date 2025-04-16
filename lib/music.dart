import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Músicas e Tons',
      home: MusicListPage(),
    );
  }
}

class MusicListPage extends StatefulWidget {
  @override
  _MusicListPageState createState() => _MusicListPageState();
}

class _MusicListPageState extends State<MusicListPage> {
  final TextEditingController _musicController = TextEditingController();
  final TextEditingController _keyController = TextEditingController();

  List<Map<String, String>> _musicList = [];

  @override
  void initState() {
    super.initState();
    _loadMusicList();
  }

  Future<void> _loadMusicList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('musics');
    if (data != null) {
      setState(() {
        _musicList = List<Map<String, String>>.from(json.decode(data));
      });
    }
  }

  Future<void> _saveMusicList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('musics', json.encode(_musicList));
  }

  void _addMusic() {
    final musicName = _musicController.text.trim();
    final musicKey = _keyController.text.trim();

    if (musicName.isNotEmpty && musicKey.isNotEmpty) {
      setState(() {
        _musicList.add({'name': musicName, 'key': musicKey});
        _musicController.clear();
        _keyController.clear();
        _saveMusicList();
      });
    }
  }

  void _deleteMusic(int index) {
    setState(() {
      _musicList.removeAt(index);
      _saveMusicList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Minhas Músicas')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _musicController,
              decoration: InputDecoration(labelText: 'Nome da música'),
            ),
            TextField(
              controller: _keyController,
              decoration: InputDecoration(labelText: 'Tom da música'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addMusic,
              child: Text('Adicionar'),
            ),
            Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: _musicList.length,
                itemBuilder: (context, index) {
                  final music = _musicList[index];
                  return ListTile(
                    title: Text(music['name'] ?? ''),
                    subtitle: Text('Tom: ${music['key']}'),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteMusic(index),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}