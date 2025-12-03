import 'package:file_picker/file_picker.dart';
import 'package:flipper/components/pdf_list_item.dart';
import 'package:flipper/pdf_viewer/pdf_viewer_page.dart';
import 'package:flipper/repositories/pdf_repository.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PdfRepository _repository = PdfRepository();
  List<String> _pdfFiles = [];
  Map<String, String> _customNames = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final history = await _repository.loadHistory();
    final customNames = await _repository.loadCustomNames();

    setState(() {
      _pdfFiles = history;
      _customNames = customNames;
      _isLoading = false;
    });
  }

  Future<void> _renameFile(String filePath, String newName) async {
    setState(() {
      _customNames[filePath] = newName;
    });
    await _repository.saveCustomNames(_customNames);
  }

  Future<void> _deleteFile(String filePath) async {
    await _repository.deleteFile(filePath);
    
    // Reload data to sync with repository
    await _loadData();
  }

  Future<void> _showRenameDialog(String filePath) async {
    final currentName = _customNames[filePath] ?? path.basename(filePath);
    // If using default name (no extension), remove unique timestamp for display if possible?
    // Currently implementation simply uses basename.
    // Let's keep it simple as before.
    
    final TextEditingController controller = TextEditingController(text: currentName);

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('ファイル名の変更'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "新しい名前を入力"),
            autofocus: true,
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('キャンセル'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('保存'),
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  _renameFile(filePath, controller.text);
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showDeleteConfirmation(String filePath) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('削除の確認'),
          content: const Text('このファイルを削除してもよろしいですか？\nこの操作は取り消せません。'),
          actions: <Widget>[
            TextButton(
              child: const Text('キャンセル'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('削除', style: TextStyle(color: Colors.red)),
              onPressed: () {
                _deleteFile(filePath);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickPDF(BuildContext context) async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      final String originalPath = result.files.single.path!;
      
      try {
        final savedPath = await _repository.addFile(originalPath);
        
        // Set initial custom name (original filename without extension)
        final fileName = path.basename(originalPath);
        final nameWithoutExtension = path.basenameWithoutExtension(fileName);
        await _renameFile(savedPath, nameWithoutExtension);
        
        await _loadData();
        
        if (context.mounted) {
          _openPdf(context, savedPath);
        }
      } catch (e) {
        debugPrint('Error adding file: $e');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('ファイルの追加に失敗しました: $e')),
          );
        }
      }
    }
  }

  void _openPdf(BuildContext context, String filePath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PdfViewerPage(filePath: filePath),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flipper'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pdfFiles.isEmpty
              ? const Center(child: Text('まだフリップがありません。'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _pdfFiles.length,
                  itemBuilder: (context, index) {
                    final filePath = _pdfFiles[index];
                    final displayName = _customNames[filePath] ?? path.basename(filePath);
                    return PdfListItem(
                      filePath: filePath,
                      displayName: displayName,
                      onTap: () => _openPdf(context, filePath),
                      onRename: () => _showRenameDialog(filePath),
                      onDelete: () => _showDeleteConfirmation(filePath),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _pickPDF(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
