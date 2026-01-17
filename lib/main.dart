import 'package:flutter/material.dart';
import 'package:desktop_window/desktop_window.dart';
import 'dart:io';
import 'services/storage_service.dart';
import 'services/archive_service.dart';
import 'screens/library_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    await DesktopWindow.setMinWindowSize(const Size(800, 600));
  }

  final storageService = StorageService();
  await storageService.init();

  final archiveService = ArchiveService();
  // Очистка кэша при запуске (опционально)
  await archiveService.cleanCache();

  runApp(ComicReaderApp(
    storageService: storageService,
    archiveService: archiveService,
  ));
}

class ComicReaderApp extends StatelessWidget {
  final StorageService storageService;
  final ArchiveService archiveService;

  const ComicReaderApp({
    super.key,
    required this.storageService,
    required this.archiveService,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ComicReader',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: LibraryScreen(
        storageService: storageService,
        archiveService: archiveService,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}