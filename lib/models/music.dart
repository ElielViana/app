
import 'dart:convert';

class Music {
  final String name;
  final String tone;
  final String? url;
  final String category;
  final String? imagePath;

  Music({
    required this.name,
    required this.tone,
    this.url,
    required this.category,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'tone': tone,
      'url': url,
      'category': category,
      'imagePath': imagePath,
    };
  }

  factory Music.fromMap(Map<String, dynamic> map) {
    return Music(
      name: map['name'] ?? '',
      tone: map['tone'] ?? '',
      url: map['url'],
      category: map['category'] ?? '',
      imagePath: map['imagePath'],
    );
  }

  static String encode(List<Music> musics) =>
      json.encode(musics.map((m) => m.toMap()).toList());

  static List<Music> decode(String musics) =>
      (json.decode(musics) as List).map((e) => Music.fromMap(e)).toList();
}
