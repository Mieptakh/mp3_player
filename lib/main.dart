import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MicroHelixMusicApp());
}

class MicroHelixMusicApp extends StatelessWidget {
  const MicroHelixMusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MicroHelix MP3',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Tema Warna MicroHelix
        scaffoldBackgroundColor: const Color(0xFF292929),
        primaryColor: const Color(0xFF9024ad),
        fontFamily: 'Poppins', // Menggunakan font lokal
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9024ad),
          brightness: Brightness.dark,
        ),
      ),
      home: const MusicPlayerHome(),
    );
  }
}

class MusicPlayerHome extends StatefulWidget {
  const MusicPlayerHome({super.key});

  @override
  State<MusicPlayerHome> createState() => _MusicPlayerHomeState();
}

class _MusicPlayerHomeState extends State<MusicPlayerHome> {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  // State untuk menyimpan lagu yang sedang diputar
  SongModel? currentSong;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    requestPermission();
  }

  // Meminta izin akses storage secara offline
  void requestPermission() async {
    await Permission.storage.request();
    setState(() {});
  }

  // Fungsi putar lagu
  void playSong(SongModel song) {
    try {
      _audioPlayer.setAudioSource(AudioSource.uri(Uri.parse(song.uri!)));
      _audioPlayer.play();
      setState(() {
        currentSong = song;
        isPlaying = true;
      });
    } catch (e) {
      debugPrint("Gagal memutar lagu: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "MicroHelix Player",
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF9024ad)),
        ),
        actions: [
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.magnifyingGlass, size: 20),
            onPressed: () {},
          ),
        ],
      ),
      body: FutureBuilder<List<SongModel>>(
        future: _audioQuery.querySongs(
          sortType: null,
          orderType: OrderType.ASC_ALPHABET,
          uriType: UriType.EXTERNAL,
          ignoreCase: true,
        ),
        builder: (context, item) {
          if (item.data == null) return const Center(child: CircularProgressIndicator());
          if (item.data!.isEmpty) return const Center(child: Text("Lagu tidak ditemukan"));

          return ListView.builder(
            itemCount: item.data!.length,
            padding: const EdgeInsets.only(bottom: 100), // Spasi untuk mini player
            itemBuilder: (context, index) {
              final song = item.data![index];
              return ListTile(
                leading: QueryArtworkWidget(
                  id: song.id,
                  type: ArtworkType.AUDIO,
                  nullArtworkWidget: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF9024ad).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const FaIcon(FontAwesomeIcons.music, color: Color(0xFF9024ad)),
                  ),
                ),
                title: Text(
                  song.displayNameWOExt,
                  maxLines: 1,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
                ),
                subtitle: Text(
                  song.artist ?? "Unknown Artist",
                  style: TextStyle(color: Colors.white.withOpacity(0.6)),
                ),
                onTap: () => playSong(song),
              );
            },
          );
        },
      ),
      // Mini Player di bagian bawah
      bottomSheet: currentSong == null 
        ? null 
        : Container(
            height: 80,
            color: const Color(0xFF1E1E1E),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const FaIcon(FontAwesomeIcons.compactDisc, color: Color(0xFF9024ad)),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentSong!.displayNameWOExt,
                        maxLines: 1,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(currentSong!.artist ?? "Unknown", style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                IconButton(
                  icon: FaIcon(
                    isPlaying ? FontAwesomeIcons.pause : FontAwesomeIcons.play,
                    color: const Color(0xFF9024ad),
                  ),
                  onPressed: () {
                    if (isPlaying) {
                      _audioPlayer.pause();
                    } else {
                      _audioPlayer.play();
                    }
                    setState(() => isPlaying = !isPlaying);
                  },
                )
              ],
            ),
          ),
    );
  }
}