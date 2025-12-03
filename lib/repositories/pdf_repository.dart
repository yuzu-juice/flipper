import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PdfRepository {
  static const String _historyKey = 'pdf_history';
  static const String _customNamesKey = 'pdf_custom_names';

  Future<List<String>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? [];
  }

  Future<Map<String, String>> loadCustomNames() async {
    final prefs = await SharedPreferences.getInstance();
    final String? customNamesJson = prefs.getString(_customNamesKey);
    if (customNamesJson != null) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(customNamesJson);
        return decoded.map((key, value) => MapEntry(key, value.toString()));
      } catch (e) {
        debugPrint('Error loading custom names: $e');
      }
    }
    return {};
  }

  Future<void> saveCustomNames(Map<String, String> customNames) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_customNamesKey, jsonEncode(customNames));
  }

  Future<String> addFile(String sourcePath) async {
    final directory = await getApplicationDocumentsDirectory();
    final fileName = path.basename(sourcePath);
    
    // Create a unique filename
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = path.extension(fileName);
    final nameWithoutExtension = path.basenameWithoutExtension(fileName);
    final newFileName = '${nameWithoutExtension}_$timestamp$extension';
    final savedPath = path.join(directory.path, newFileName);

    await File(sourcePath).copy(savedPath);
    
    // Add to history
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_historyKey) ?? [];
    
    // Remove if exists (to move to top)
    if (history.contains(savedPath)) {
      history.remove(savedPath);
    }
    history.insert(0, savedPath);
    await prefs.setStringList(_historyKey, history);

    return savedPath;
  }

  Future<void> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting file: $e');
      // Even if file deletion fails, we should probably remove it from history
    }

    final prefs = await SharedPreferences.getInstance();
    
    // Update history
    final history = prefs.getStringList(_historyKey) ?? [];
    history.remove(filePath);
    await prefs.setStringList(_historyKey, history);

    // Update custom names
    final customNames = await loadCustomNames();
    if (customNames.containsKey(filePath)) {
      customNames.remove(filePath);
      await saveCustomNames(customNames);
    }
  }
  
  Future<void> updateHistoryOrder(List<String> newHistory) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_historyKey, newHistory);
  }
}
