import 'dart:io';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/media_item.dart';

class VaultService {
  static const String _prefsKey = 'vault_media_items';
  static const _uuid = Uuid();

  // Get the private vault directory
  static Future<Directory> getVaultDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final vaultDir = Directory('${appDir.path}/vault');
    if (!await vaultDir.exists()) {
      await vaultDir.create(recursive: true);
    }
    return vaultDir;
  }

  // Load all hidden media items from SharedPreferences
  static Future<List<MediaItem>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_prefsKey) ?? [];
    final items = jsonList.map((e) => MediaItem.fromJson(e)).toList();
    // Filter out items where the file no longer exists
    final validItems = <MediaItem>[];
    for (final item in items) {
      if (await File(item.filePath).exists()) {
        validItems.add(item);
      }
    }
    if (validItems.length != items.length) {
      await _saveItems(validItems);
    }
    return validItems..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  // Save list to SharedPreferences
  static Future<void> _saveItems(List<MediaItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, items.map((e) => e.toJson()).toList());
  }

  // Import a file into the vault
  static Future<MediaItem> hideFile(String sourcePath, MediaType type) async {
    final vaultDir = await getVaultDirectory();
    final id = _uuid.v4();
    final originalFile = File(sourcePath);
    final originalName = sourcePath.split('/').last.split('\\').last;
    final extension = originalName.contains('.') ? '.${originalName.split('.').last}' : '';
    final vaultFilePath = '${vaultDir.path}/$id$extension';
    
    // Copy file into vault directory
    await originalFile.copy(vaultFilePath);

    final item = MediaItem(
      id: id,
      filePath: vaultFilePath,
      type: type,
      dateAdded: DateTime.now(),
      originalName: originalName,
    );

    final items = await loadItems();
    items.add(item);
    await _saveItems(items);
    return item;
  }

  // Unhide: copy the file back to public gallery and remove from vault
  static Future<void> unhideFile(MediaItem item) async {
    final file = File(item.filePath);
    if (!await file.exists()) {
      throw Exception('Vault file not found.');
    }

    // Save to public gallery using gal package
    if (item.type == MediaType.image) {
      await Gal.putImage(item.filePath);
    } else {
      await Gal.putVideo(item.filePath);
    }

    // Delete from vault
    await file.delete();

    // Remove from list
    final items = await loadItems();
    items.removeWhere((e) => e.id == item.id);
    await _saveItems(items);
  }

  // Delete permanently from vault
  static Future<void> deleteFile(MediaItem item) async {
    final file = File(item.filePath);
    if (await file.exists()) {
      await file.delete();
    }
    final items = await loadItems();
    items.removeWhere((e) => e.id == item.id);
    await _saveItems(items);
  }
}
