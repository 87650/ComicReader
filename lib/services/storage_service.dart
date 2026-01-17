import 'package:hive_flutter/hive_flutter.dart';
import '../models/comic.dart';

class StorageService {
  static const String _boxName = 'comics_box';
  late Box<Comic> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ComicAdapter());
    Hive.registerAdapter(ScaleModeAdapter());
    _box = await Hive.openBox<Comic>(_boxName);
  }

  List<Comic> getComics() {
    return _box.values.toList();
  }

  Future<void> addComic(Comic comic) async {
    if (!_box.containsKey(comic.id)) {
      await _box.put(comic.id, comic);
    }
  }

  Future<void> removeComic(String id) async {
    await _box.delete(id);
  }

  Future<void> updateComic(Comic comic) async {
    await comic.save();
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
