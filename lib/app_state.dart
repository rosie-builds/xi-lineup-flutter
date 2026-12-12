import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'formations.dart';
import 'i18n.dart';
import 'models.dart';
import 'store.dart';

class AppState extends ChangeNotifier {
  AppState(this.store);

  final TeamStore store;

  List<Team> teams = [];
  String lang = 'ar';
  bool ready = false;

  bool get isAr => lang == 'ar';
  L get l => L(isAr);

  Future<void> init() async {
    final data = await store.load();
    teams = data.teams;
    lang = data.lang == 'en' ? 'en' : 'ar';
    ready = true;
    notifyListeners();
  }

  Future<void> _persist() => store.save(teams, lang);

  void setLang(String value) {
    lang = value == 'en' ? 'en' : 'ar';
    notifyListeners();
    _persist();
  }

  void toggleLang() => setLang(isAr ? 'en' : 'ar');

  Team? teamById(String id) {
    for (final t in teams) {
      if (t.id == id) return t;
    }
    return null;
  }

  Team createTeam([String? name]) {
    final team = Team(
      id: _newId(),
      name: (name == null || name.trim().isEmpty)
          ? (isAr ? 'فريقي' : 'My team')
          : name.trim(),
      formation: '433',
      players: [],
      lineup: List<String?>.filled(formationSlots('433').length, null),
      bench: [],
      kit: Kit.presets[0],
    );
    teams = [team, ...teams];
    notifyListeners();
    _persist();
    return team;
  }

  void touch(Team team) {
    team.updatedAt = DateTime.now().millisecondsSinceEpoch;
    // Replacing the list identity keeps ListView builders honest.
    teams = [...teams];
    notifyListeners();
    _persist();
  }

  void deleteTeam(String id) {
    teams = teams.where((t) => t.id != id).toList();
    notifyListeners();
    _persist();
  }

  void changeFormation(Team team, String key) {
    if (team.formation == key) return;
    final oldSlots = formationSlots(team.formation);
    final newSlots = formationSlots(key);
    final positions = {for (final p in team.players) p.id: p.pos};
    final remapped = remapLineup(
      oldSlots: oldSlots,
      oldLineup: team.lineup,
      newSlots: newSlots,
      posOf: (id) => positions[id] ?? PlayerPos.mf,
    );
    team.lineup = remapped;
    team.formation = key;
    touch(team);
  }

  Future<void> savePhotoBytes(Uint8List bytes, String ext) async {
    await store.savePhoto(bytes, ext);
  }

  Future<String?> storePhoto(Uint8List bytes, String ext) => store.savePhoto(bytes, ext);

  String _newId() {
    final rnd = Random();
    return '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
        '${rnd.nextInt(1 << 20).toRadixString(36)}';
  }

  String newPlayerId() => _newId();
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope missing');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope missing');
    return scope!.notifier!;
  }
}
