// ignore_for_file: deprecated_member_use
import 'package:app/screens/music_tone_home.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDarkMode') ?? false;
  runApp(MusicToneApp(isDark: isDark));
}

class MusicToneApp extends StatefulWidget {
  final bool isDark;

  MusicToneApp({required this.isDark});

  @override
  State<MusicToneApp> createState() => _MusicToneAppState();
}

class _MusicToneAppState extends State<MusicToneApp> {
  late bool _isDark;

  @override
  void initState() {
    _isDark = widget.isDark;
    super.initState();
  }

  void _toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
    setState(() {
      _isDark = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Repertório Musical',
      debugShowCheckedModeBanner: false,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.greenAccent,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: MusicToneHome(isDark: _isDark, onToggleTheme: _toggleTheme),
    );
  }
}



// void _exportGroupToPDF(String category, List<Music> songs) async {
//   final pdf = pw.Document();

//   pdf.addPage(
//     pw.MultiPage(
//       build: (context) => [
//         pw.Text('Categoria: $category', style: pw.TextStyle(fontSize: 20)),
//         pw.SizedBox(height: 10),
//         ...songs.map((song) => pw.Text(
//           '${song.name} - ${song.tone}${song.url != null ? ' (${song.url})' : ''}',
//         )),
//       ],
//     ),
//   );

//   await Printing.layoutPdf(onLayout: (format) => pdf.save());
// }

// void _shareGroupToWhatsApp(String category, List<Music> songs) {
//   final content = 'Categoria: $category\n\n' +
//       songs.map((s) => '${s.name} - ${s.tone}${s.url != null ? ' (${s.url})' : ''}').join('\n');
//   Share.share(content);
// }
