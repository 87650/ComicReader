import 'package:flutter_test/flutter_test.dart';
import 'package:comic_reader/main.dart';
import 'package:comic_reader/services/storage_service.dart';
import 'package:comic_reader/services/archive_service.dart';

void main() {
  testWidgets('ComicReader smoke test', (WidgetTester tester) async {
    // В тестах сложно инициализировать Hive и реальные сервисы без моков
    // Поэтому просто проверяем, что приложение создается (базовый тест)
    final storageService = StorageService();
    final archiveService = ArchiveService();
    
    await tester.pumpWidget(ComicReaderApp(
      storageService: storageService,
      archiveService: archiveService,
    ));

    expect(find.byType(ComicReaderApp), findsOneWidget);
  });
}