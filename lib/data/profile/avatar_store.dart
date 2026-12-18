import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Device-local profile avatar. Relative filename is stored in prefs.
class AvatarStore {
  AvatarStore({
    required SharedPreferences prefs,
    Uuid? uuid,
  })  : _prefs = prefs,
        _uuid = uuid ?? const Uuid();

  static const _prefsKey = 'profile_avatar_file';

  final SharedPreferences _prefs;
  final Uuid _uuid;

  Future<Directory> _dir() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'avatars'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String? readRelativeName() => _prefs.getString(_prefsKey);

  Future<String> absolutePath(String relativeName) async {
    final dir = await _dir();
    return p.join(dir.path, relativeName);
  }

  Future<File?> currentFile() async {
    final relative = readRelativeName();
    if (relative == null || relative.isEmpty) return null;
    if (relative.contains('/') ||
        relative.contains('\\') ||
        relative.contains('..')) {
      return null;
    }
    final file = File(await absolutePath(relative));
    if (!await file.exists()) return null;
    return file;
  }

  Future<File?> importFromPath(String sourcePath) async {
    final ext = p.extension(sourcePath).replaceFirst('.', '').toLowerCase();
    final safeExt =
        (ext == 'png' || ext == 'webp' || ext == 'heic') ? ext : 'jpg';
    final name = '${_uuid.v4()}.$safeExt';
    final dest = File(await absolutePath(name));
    await File(sourcePath).copy(dest.path);

    final previous = readRelativeName();
    await _prefs.setString(_prefsKey, name);
    if (previous != null && previous != name) {
      await _deleteRelative(previous);
    }
    return dest;
  }

  Future<void> clear() async {
    final previous = readRelativeName();
    await _prefs.remove(_prefsKey);
    if (previous != null) {
      await _deleteRelative(previous);
    }
  }

  Future<void> _deleteRelative(String relativeName) async {
    try {
      final file = File(await absolutePath(relativeName));
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Best-effort cleanup.
    }
  }
}
