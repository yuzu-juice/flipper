import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfx/pdfx.dart';

class PdfViewerController extends ChangeNotifier {
  final String filePath;
  PdfDocument? _pdfDocument;
  Uint8List? _currentPageImage;
  int _currentPage = 1;
  int _pageCount = 0;
  bool _isLoadingPage = false;

  PdfViewerController({required this.filePath});

  Uint8List? get currentPageImage => _currentPageImage;
  bool get isLoadingPage => _isLoadingPage;

  Future<void> loadDocument(BuildContext context) async {
    try {
      _pdfDocument = await PdfDocument.openFile(filePath);
      _pageCount = _pdfDocument!.pagesCount;

      // Determine orientation based on the first page
      final firstPage = await _pdfDocument!.getPage(1);
      if (firstPage.width > firstPage.height) {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      } else {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]);
      }
      await firstPage.close();

      if (context.mounted) {
        renderPage(context, _currentPage);
      }
    } catch (e) {
      debugPrint('Error loading PDF: $e');
      // Handle error appropriately (e.g., notify listeners or throw)
    }
  }

  Future<void> renderPage(BuildContext context, int pageNum) async {
    if (_pdfDocument == null || _isLoadingPage || !context.mounted) return;

    _isLoadingPage = true;
    _currentPage = pageNum.clamp(1, _pageCount);
    notifyListeners();

    try {
      final screenWidth = MediaQuery.of(context).size.width;
      final screenHeight = MediaQuery.of(context).size.height;
      final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;

      final page = await _pdfDocument!.getPage(_currentPage);
      final pdfPageWidth = page.width;
      final pdfPageHeight = page.height;

      double targetRenderWidth = screenWidth;
      double targetRenderHeight = screenWidth * (pdfPageHeight / pdfPageWidth);

      if (targetRenderHeight > screenHeight) {
        targetRenderHeight = screenHeight;
        targetRenderWidth = screenHeight * (pdfPageWidth / pdfPageHeight);
      }

      final pageImage = await page.render(
        width: targetRenderWidth * devicePixelRatio,
        height: targetRenderHeight * devicePixelRatio,
        format: PdfPageImageFormat.png,
        backgroundColor: '#FFFFFF',
      );
      await page.close();

      if (context.mounted) {
        _currentPageImage = pageImage?.bytes;
        _isLoadingPage = false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error rendering page: $e');
      _isLoadingPage = false;
      notifyListeners();
    }
  }

  void goToNextPage(BuildContext context) {
    if (_currentPage < _pageCount) {
      renderPage(context, _currentPage + 1);
    }
  }

  void goToPreviousPage(BuildContext context) {
    if (_currentPage > 1) {
      renderPage(context, _currentPage - 1);
    }
  }
  
  void handleVerticalDragEnd(DragEndDetails details, BuildContext context) {
    if (details.primaryVelocity != null) {
      if (details.primaryVelocity! < -500) {
        goToNextPage(context);
      } else if (details.primaryVelocity! > 500) {
        goToPreviousPage(context);
      }
    }
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([]);
    _pdfDocument?.close();
    super.dispose();
  }
}
