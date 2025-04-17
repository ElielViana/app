import 'package:flutter/material.dart';
import 'package:app/models/music.dart';
import 'package:app/widgets/music_tile.dart';

class SongList extends StatelessWidget {
  final Map<String, List<Music>> categorized;
  final String searchTerm;
  final ValueChanged<int> onEditSong;
  final ValueChanged<int> onDeleteSong;
  final ValueChanged<String> onUrlTap;

  const SongList({
    super.key,
    required this.categorized,
    required this.searchTerm,
    required this.onEditSong,
    required this.onDeleteSong,
    required this.onUrlTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: categorized.entries
          .where((entry) => entry.key.toLowerCase().contains(searchTerm))
          .map((entry) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          child: ExpansionTile(
            collapsedTextColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            collapsedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            tilePadding: EdgeInsets.symmetric(horizontal: 16),
            collapsedBackgroundColor: Theme.of(context).brightness == Brightness.dark
                ? Colors.greenAccent.withOpacity(0.05)
                : Colors.greenAccent,
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? Colors.greenAccent.withOpacity(0.05)
                : Colors.greenAccent.withOpacity(0.1).withOpacity(0.5),
            textColor: Theme.of(context).colorScheme.onSurface,
            iconColor: Theme.of(context).colorScheme.primary,
            collapsedIconColor: Colors.white,
            title: Text(
              entry.key,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            children: entry.value.map((song) {
              final globalIndex = categorized.entries
                  .takeWhile((e) => e.key != entry.key)
                  .fold(0, (sum, e) => sum + e.value.length) +
                  categorized[entry.key]!.indexOf(song);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: MusicTile(
                  song: song,
                  onEdit: () => onEditSong(globalIndex),
                  onDelete: () => onDeleteSong(globalIndex),
                  onUrlTap: song.url != null ? () => onUrlTap(song.url!) : null,
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}