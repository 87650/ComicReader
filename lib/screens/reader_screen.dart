import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:photo_view/photo_view.dart';
import '../models/comic.dart';
import '../services/archive_service.dart';
import '../services/storage_service.dart';
import '../widgets/page_indicator.dart';

class ReaderScreen extends StatefulWidget {
  final Comic comic;
  final ArchiveService archiveService;
  final StorageService storageService;

  const ReaderScreen({
    super.key,
    required this.comic,
    required this.archiveService,
    required this.storageService,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late PageController _pageController;
  List<String> _pages = [];
  bool _isLoading = true;
  late ScaleMode _currentScaleMode;
  
  // Новые функции
  bool _showControls = true;
  bool _isMagnifierActive = false;
  bool _isInverted = false;
  double _brightness = 1.0;
  Offset _magnifierPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    _currentScaleMode = widget.comic.scaleMode;
    _pageController = PageController(initialPage: widget.comic.lastPage);
    _loadPages();
  }

  Future<void> _loadPages() async {
    try {
      final pages = await widget.archiveService.extractImages(widget.comic.filePath);
      setState(() {
        _pages = pages;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        _showError('Ошибка при открытии архива: $e');
      }
    }
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ошибка'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    ).then((_) => Navigator.of(context).pop());
  }

  void _onPageChanged(int index) {
    setState(() {
      widget.comic.lastPage = index;
    });
    widget.storageService.updateComic(widget.comic);
  }

  void _nextPage() {
    if (_pageController.page! < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_pageController.page! > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
      );
    }
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Shortcuts(
        shortcuts: <LogicalKeySet, Intent>{
          LogicalKeySet(LogicalKeyboardKey.escape): const DismissIntent(),
        },
        child: Actions(
          actions: <Type, Action<Intent>>{
            DismissIntent: CallbackAction<DismissIntent>(onInvoke: (i) => Navigator.of(context).pop()),
          },
          child: Focus(
            autofocus: true,
            onKey: (node, event) {
              if (event is RawKeyDownEvent) {
                if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
                  _nextPage();
                  return KeyEventResult.handled;
                } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                  _prevPage();
                  return KeyEventResult.handled;
                } else if (event.logicalKey == LogicalKeyboardKey.escape) {
                  Navigator.of(context).pop();
                  return KeyEventResult.handled;
                }
              }
              return KeyEventResult.ignored;
            },
            child: Stack(
              children: [
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (_pages.isEmpty)
                  const Center(child: Text('Нет изображений в архиве', style: TextStyle(color: Colors.white)))
                else
                  GestureDetector(
                    onTapUp: (details) {
                      final width = MediaQuery.of(context).size.width;
                      if (details.globalPosition.dx < width / 4) {
                        _prevPage();
                      } else if (details.globalPosition.dx > width * 3 / 4) {
                        _nextPage();
                      } else {
                        _toggleControls();
                      }
                    },
                    onPanUpdate: _isMagnifierActive 
                      ? (details) => setState(() => _magnifierPosition = details.globalPosition)
                      : null,
                    child: MouseRegion(
                      onHover: (event) {
                        if (_isMagnifierActive) {
                          setState(() => _magnifierPosition = event.position);
                        }
                      },
                      child: Listener(
                        onPointerSignal: (pointerSignal) {
                          if (pointerSignal is PointerScrollEvent) {
                            if (pointerSignal.scrollDelta.dy > 0) {
                              _nextPage();
                            } else {
                              _prevPage();
                            }
                          }
                        },
                        child: ColorFiltered(
                          colorFilter: ColorFilter.matrix([
                            _isInverted ? -1.0 : 1.0, 0, 0, 0, _isInverted ? 255 : 0,
                            0, _isInverted ? -1.0 : 1.0, 0, 0, _isInverted ? 255 : 0,
                            0, 0, _isInverted ? -1.0 : 1.0, 0, _isInverted ? 255 : 0,
                            0, 0, 0, 1, 0,
                          ]),
                          child: Opacity(
                            opacity: _brightness.clamp(0.1, 1.0),
                            child: PageView.builder(
                              itemCount: _pages.length,
                              controller: _pageController,
                              onPageChanged: _onPageChanged,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                return PhotoView(
                                  imageProvider: FileImage(File(_pages[index])),
                                  initialScale: _currentScaleMode == ScaleMode.contain 
                                      ? PhotoViewComputedScale.contained 
                                      : _currentScaleMode == ScaleMode.fitWidth
                                          ? PhotoViewComputedScale.covered
                                          : PhotoViewComputedScale.contained,
                                  basePosition: Alignment.topCenter,
                                  backgroundDecoration: const BoxDecoration(color: Colors.black),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Лупа
                if (_isMagnifierActive)
                  Positioned(
                    left: _magnifierPosition.dx - 100,
                    top: _magnifierPosition.dy - 100,
                    child: RawMagnifier(
                      decoration: MagnifierDecoration(
                        shape: CircleBorder(side: BorderSide(color: Colors.white, width: 2)),
                      ),
                      size: Size(200, 200),
                      magnificationScale: 2.0,
                    ),
                  ),
                
                // Верхняя панель
                if (!_isLoading && _pages.isNotEmpty)
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 200),
                    top: _showControls ? 0 : -100,
                    left: 0,
                    right: 0,
                    child: Container(
                      color: Colors.black54,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: SafeArea(
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back, color: Colors.white),
                              onPressed: () => Navigator.of(context).pop(),
                              tooltip: 'Назад',
                            ),
                            const Spacer(),
                            IconButton(
                              icon: Icon(_isMagnifierActive ? Icons.zoom_in : Icons.search, 
                                        color: _isMagnifierActive ? Colors.blue : Colors.white),
                              onPressed: () => setState(() => _isMagnifierActive = !_isMagnifierActive),
                              tooltip: 'Лупа',
                            ),
                            IconButton(
                              icon: Icon(_isInverted ? Icons.dark_mode : Icons.light_mode, color: Colors.white),
                              onPressed: () => setState(() => _isInverted = !_isInverted),
                              tooltip: 'Инверсия (Ночной режим)',
                            ),
                            DropdownButton<ScaleMode>(
                              value: _currentScaleMode,
                              dropdownColor: Colors.black87,
                              style: const TextStyle(color: Colors.white),
                              underline: Container(),
                              items: const [
                                DropdownMenuItem(value: ScaleMode.contain, child: Text('Вписать')),
                                DropdownMenuItem(value: ScaleMode.fitWidth, child: Text('По ширине')),
                                DropdownMenuItem(value: ScaleMode.fitHeight, child: Text('По высоте')),
                              ],
                              onChanged: (mode) {
                                if (mode != null) {
                                  setState(() {
                                    _currentScaleMode = mode;
                                    widget.comic.scaleMode = mode;
                                  });
                                  widget.storageService.updateComic(widget.comic);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // Нижняя панель со слайдером
                if (!_isLoading && _pages.isNotEmpty)
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 200),
                    bottom: _showControls ? 0 : -120,
                    left: 0,
                    right: 0,
                    child: Container(
                      color: Colors.black54,
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Text('Яркость:', style: TextStyle(color: Colors.white, fontSize: 12)),
                              Expanded(
                                child: Slider(
                                  value: _brightness,
                                  min: 0.2,
                                  max: 1.0,
                                  onChanged: (v) => setState(() => _brightness = v),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Text('Страница:', style: TextStyle(color: Colors.white, fontSize: 12)),
                              Expanded(
                                child: Slider(
                                  value: widget.comic.lastPage.toDouble().clamp(0.0, (_pages.length - 1).toDouble().clamp(0.0, double.infinity)),
                                  min: 0,
                                  max: (_pages.length - 1).toDouble().clamp(0, double.infinity),
                                  divisions: (_pages.length - 1).clamp(1, 1000),
                                  label: '${widget.comic.lastPage + 1}',
                                  onChanged: (v) {
                                    _pageController.jumpToPage(v.toInt());
                                  },
                                ),
                              ),
                              PageIndicator(
                                currentPage: widget.comic.lastPage,
                                totalPages: _pages.length,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
