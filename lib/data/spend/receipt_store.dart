import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Device-local receipt image files. [relativeName] is what we store on spend rows.
class ReceiptStore {
  ReceiptStore({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  Future<Directory> _dir() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'receipts'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> absolutePath(String relativeName) async {
    final dir = await _dir();
    return p.join(dir.path, relativeName);
  }

  Future<File?> fileFor(String? relativeName) async {
    if (relativeName == null || relativeName.isEmpty) return null;
    // Reject path traversal.
    if (relativeName.contains('/') ||
        relativeName.contains('\\') ||
        relativeName.contains('..')) {
      return null;
    }
    final file = File(await absolutePath(relativeName));
    if (!await file.exists()) return null;
    return file;
  }

  /// Copies [sourcePath] into the receipts folder; returns the relative filename.
  Future<String> importFromPath(String sourcePath, {String? preferredExt}) async {
    final ext = preferredExt ??
        p.extension(sourcePath).replaceFirst('.', '').toLowerCase();
    final safeExt = (ext == 'png' || ext == 'webp' || ext == 'heic')
        ? ext
        : 'jpg';
    final name = '${_uuid.v4()}.$safeExt';
    final dest = File(await absolutePath(name));
    await File(sourcePath).copy(dest.path);
    return name;
  }

  Future<void> delete(String? relativeName) async {
    final file = await fileFor(relativeName);
    if (file == null) return;
    try {
      await file.delete();
    } catch (_) {
      // Best-effort cleanup.
    }
  }
}
