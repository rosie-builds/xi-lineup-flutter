import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'models.dart';

class AppData {
  AppData({required this.teams, required this.lang});

  final List<Team> teams;
  final String lang;

  static AppData empty() => AppData(teams: <Team>[], lang: 'ar');
}

abstract class TeamStore {
  Future<AppData> load();
  Future<void> save(List<Team> teams, String lang);
  Future<String?> savePhoto(Uint8List bytes, String ext);
}

/// Used on platforms without a documents folder (web preview builds).
class MemoryTeamStore implements TeamStore {
  MemoryTeamStore({List<Team>? teams, String lang = 'ar'})
      : _teams = teams ?? <Team>[],
        _lang = lang;

  List<Team> _teams;
  String _lang;
  int _photoSeq = 0;

  @override
  Future<AppData> load() async => AppData(teams: _teams, lang: _lang);

  @override
  Future<void> save(List<Team> teams, String lang) async {
    _teams = teams;
    _lang = lang;
  }

  @override
  Future<String?> savePhoto(Uint8List bytes, String ext) async {
    _photoSeq++;
    return 'memory://photo-$_photoSeq';
  }
}

class FileTeamStore implements TeamStore {
  Directory? _dir;

  Future<Directory> _docs() async {
    final cached = _dir;
    if (cached != null) return cached;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/xi_lineup');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _dir = dir;
    return dir;
  }

  @override
  Future<AppData> load() async {
    try {
      final dir = await _docs();
      final file = File('${dir.path}/teams.json');
      if (!await file.exists()) return AppData.empty();
      final raw = jsonDecode(await file.readAsString());
      if (raw is! Map) return AppData.empty();
      final map = Map<String, dynamic>.from(raw);
      final teams = ((map['teams'] ?? const []) as List)
          .map((e) => Team.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return AppData(teams: teams, lang: (map['lang'] ?? 'ar') as String);
    } catch (e) {
      debugPrint('XI load failed: $e');
      return AppData.empty();
    }
  }

  @override
  Future<void> save(List<Team> teams, String lang) async {
    try {
      final dir = await _docs();
      final file = File('${dir.path}/teams.json');
      final tmp = File('${dir.path}/teams.json.tmp');
      await tmp.writeAsString(jsonEncode({
        'version': 1,
        'lang': lang,
        'teams': teams.map((t) => t.toJson()).toList(),
      }));
      await tmp.rename(file.path);
    } catch (e) {
      debugPrint('XI save failed: $e');
    }
  }

  @override
  Future<String?> savePhoto(Uint8List bytes, String ext) async {
    try {
      final dir = await _docs();
      final photos = Directory('${dir.path}/photos');
      if (!await photos.exists()) {
        await photos.create(recursive: true);
      }
      final name = 'p_${DateTime.now().microsecondsSinceEpoch}.$ext';
      final file = File('${photos.path}/$name');
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (e) {
      debugPrint('XI photo save failed: $e');
      return null;
    }
  }
}

TeamStore createStore() => kIsWeb ? MemoryTeamStore() : FileTeamStore();
