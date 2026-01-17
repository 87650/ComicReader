import 'dart:io';
import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:unrar_file/unrar_file.dart';

class ArchiveService {
  static final List<String> _imageExtensions = [
    '.jpg', '.jpeg', '.png', '.webp', '.gif', '.bmp', '.tiff', '.svg'
  ];

  Future<Directory> getTempDir() async {
    final temp = await getTemporaryDirectory();
    final dir = Directory(p.join(temp.path, 'comic_reader_cache'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<List<String>> extractImages(String filePath) async {
    final tempDir = await getTempDir();
    final comicDir = Directory(p.join(tempDir.path, p.basenameWithoutExtension(filePath)));
    
    if (await comicDir.exists()) {
      await comicDir.delete(recursive: true);
    }
    await comicDir.create(recursive: true);

    final ext = p.extension(filePath).toLowerCase();
    if (ext == '.zip' || ext == '.cbz' || ext == '.epub') {
      await _extractZip(filePath, comicDir.path);
    } else if (ext == '.rar' || ext == '.cbr') {
      await _extractRar(filePath, comicDir.path);
    } else {
      throw Exception('Неподдерживаемый формат файла: $ext');
    }

    final files = comicDir.listSync(recursive: true)
        .whereType<File>()
        .where((file) {
          final ext = p.extension(file.path).toLowerCase();
          return _imageExtensions.contains(ext);
        })
        .map((file) => file.path)
        .toList();

    debugPrint('Извлечено файлов: ${files.length} из $filePath');
    
    files.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return files;
  }

  Future<void> _extractZip(String filePath, String destination) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      debugPrint('Файл не найден: $filePath');
      return;
    }

    final bytes = file.readAsBytesSync();
    
    final archive = ZipDecoder().decodeBytes(bytes);

    for (final file in archive) {
      if (file.isFile) {
        final content = file.content;
        if (content == null) continue;
        
        final List<int> data = content is List<int> ? content : (content as dynamic).toBytes();
        
        final outPath = p.join(destination, file.name.replaceAll('\\', '/'));
        final outFile = File(outPath);
        outFile.createSync(recursive: true);
        outFile.writeAsBytesSync(data);
      }
    }
  }

  Future<void> _extractRar(String filePath, String destination) async {
    await UnrarFile.extract_rar(filePath, destination);
  }

  Future<String?> getCoverImage(String filePath) async {
    try {
      final images = await extractImages(filePath);
      return images.isNotEmpty ? images.first : null;
    } catch (e) {
      return null;
    }
  }

  Future<void> cleanCache() async {
    final tempDir = await getTempDir();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  }
}
