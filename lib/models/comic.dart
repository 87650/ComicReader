import 'package:hive/hive.dart';

part 'comic.g.dart';

@HiveType(typeId: 1)
enum ScaleMode {
  @HiveField(0)
  fitWidth,
  @HiveField(1)
  fitHeight,
  @HiveField(2)
  contain,
}

@HiveType(typeId: 0)
class Comic extends HiveObject {
  @HiveField(0)
  final String filePath;

  @HiveField(1)
  final String name;

  @HiveField(2)
  int lastPage;

  @HiveField(3)
  ScaleMode scaleMode;

  Comic({
    required this.filePath,
    required this.name,
    this.lastPage = 0,
    this.scaleMode = ScaleMode.contain,
  });

  String get id => filePath;
}
