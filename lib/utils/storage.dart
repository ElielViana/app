
import 'package:shared_preferences/shared_preferences.dart';
import '../models/music.dart';

class StorageHelper {
  static Future<List<Music>> loadSongs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('songs');
    if (data != null) {
      return Music.decode(data);
    }
    return [];
  }

  static Future<void> saveSongs(List<Music> songs) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('songs', Music.encode(songs));
  }
}
