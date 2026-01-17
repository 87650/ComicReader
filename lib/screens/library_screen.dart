import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import '../models/comic.dart';
import '../services/storage_service.dart';
import '../services/archive_service.dart';
import '../widgets/comic_card.dart';
import 'reader_screen.dart';

class LibraryScreen extends StatefulWidget {
  final StorageService storageService;
  final ArchiveService archiveService;

  const LibraryScreen({
    super.key,
    required this.storageService,
    required this.archiveService,
  });

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  List<Comic> _comics = [];
  Map<String, String?> _covers = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadComics();
  }

  Future<void> _loadComics() async {
    setState(() => _isLoading = true);
    final comics = widget.storageService.getComics();
    final Map<String, String?> covers = {};
    
    for (var comic in comics) {
      covers[comic.id] = await widget.archiveService.getCoverImage(comic.filePath);
    }

    setState(() {
      _comics = comics;
      _covers = covers;
      _isLoading = false;
    });
  }

  Future<void> _addComic() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip', 'cbz', 'rar', 'cbr', 'epub'],
    );

    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      final comic = Comic(
        filePath: path,
        name: p.basenameWithoutExtension(path),
      );
      
      await widget.storageService.addComic(comic);
      await _loadComics();
    }
  }

  Future<void> _deleteComic(Comic comic) async {
    await widget.storageService.removeComic(comic.id);
    await _loadComics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ComicReader - Библиотека'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addComic,
            tooltip: 'Добавить комикс',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _comics.isEmpty
              ? const Center(child: Text('Библиотека пуста. Добавьте комикс.'))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: _comics.length,
                  itemBuilder: (context, index) {
                    final comic = _comics[index];
                    return ComicCard(
                      comic: comic,
                      coverPath: _covers[comic.id],
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ReaderScreen(
                              comic: comic,
                              archiveService: widget.archiveService,
                              storageService: widget.storageService,
                            ),
                          ),
                        );
                        _loadComics(); // Refresh progress
                      },
                      onDelete: () => _deleteComic(comic),
                    );
                  },
                ),
    );
  }
}
