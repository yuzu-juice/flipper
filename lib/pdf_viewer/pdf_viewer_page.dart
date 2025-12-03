import 'package:flipper/pdf_viewer/pdf_viewer_controller.dart';
import 'package:flipper/pdf_viewer/widgets/pdf_viewer_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PdfViewerPage extends StatefulWidget {
  final String filePath;

  const PdfViewerPage({super.key, required this.filePath});

  @override
  State<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  late PdfViewerController _controller;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    _controller = PdfViewerController(filePath: widget.filePath);
    // Start loading after the first frame to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadDocument(context);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleOrientation() {
    if (MediaQuery.of(context).orientation == Orientation.portrait) {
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, child) {
          return GestureDetector(
            onLongPress: () => PdfViewerMenu.show(context, _toggleOrientation),
            onVerticalDragEnd: (details) => _controller.handleVerticalDragEnd(details, context),
            child: Center(
              child: _controller.currentPageImage != null
                  ? Image.memory(
                      _controller.currentPageImage!,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    )
                  : const CircularProgressIndicator(),
            ),
          );
        },
      ),
    );
  }
}
