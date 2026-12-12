import 'formations.dart';

export 'formations.dart' show Slot, Formation, kFormations, formationFor, formationSlots;

enum PlayerPos { gk, df, mf, fw }

extension PlayerPosInfo on PlayerPos {
  String get code => switch (this) {
        PlayerPos.gk => 'GK',
        PlayerPos.df => 'DF',
        PlayerPos.mf => 'MF',
        PlayerPos.fw => 'FW',
      };

  String label(bool ar) => switch (this) {
        PlayerPos.gk => ar ? 'حارس مرمى' : 'Goalkeeper',
        PlayerPos.df => ar ? 'دفاع' : 'Defender',
        PlayerPos.mf => ar ? 'وسط' : 'Midfielder',
        PlayerPos.fw => ar ? 'هجوم' : 'Forward',
      };

  String short(bool ar) => switch (this) {
        PlayerPos.gk => ar ? 'حارس' : 'GK',
        PlayerPos.df => ar ? 'دفاع' : 'DEF',
        PlayerPos.mf => ar ? 'وسط' : 'MID',
        PlayerPos.fw => ar ? 'هجوم' : 'FWD',
      };
}

PlayerPos posFromCode(String? c) {
  for (final p in PlayerPos.values) {
    if (p.code == c) return p;
  }
  return PlayerPos.mf;
}

class Player {
  Player({
    required this.id,
    required this.name,
    required this.number,
    required this.pos,
    this.photoPath,
  });

  String id;
  String name;
  int number;
  PlayerPos pos;

  /// Absolute file path of the photo saved inside the app documents folder.
  String? photoPath;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'number': number,
        'pos': pos.code,
        'photo': photoPath,
      };

  static Player fromJson(Map<String, dynamic> j) => Player(
        id: j['id'] as String,
        name: (j['name'] ?? '') as String,
        number: (j['number'] as num?)?.toInt() ?? 0,
        pos: posFromCode(j['pos'] as String?),
        photoPath: j['photo'] as String?,
      );

  Player clone() =>
      Player(id: id, name: name, number: number, pos: pos, photoPath: photoPath);
}

class Kit {
  const Kit(this.primary, this.secondary, this.text);

  final int primary;
  final int secondary;
  final int text;

  Map<String, dynamic> toJson() => {'p': primary, 's': secondary, 't': text};

  static Kit fromJson(Map<String, dynamic> j) => Kit(
        (j['p'] as num?)?.toInt() ?? 0xFF1D4ED8,
        (j['s'] as num?)?.toInt() ?? 0xFFFFFFFF,
        (j['t'] as num?)?.toInt() ?? 0xFFFFFFFF,
      );

  static const presets = <Kit>[
    Kit(0xFF1D4ED8, 0xFFFFFFFF, 0xFFFFFFFF), // royal blue / white
    Kit(0xFFD31F2B, 0xFFFFFFFF, 0xFFFFFFFF), // red / white
    Kit(0xFFFFFFFF, 0xFF111827, 0xFF111827), // white / black
    Kit(0xFF111827, 0xFFE7C36A, 0xFFE7C36A), // black / gold
    Kit(0xFF15803D, 0xFFFFFFFF, 0xFFFFFFFF), // green / white
    Kit(0xFF6D28D9, 0xFFF5D0FE, 0xFFFFFFFF), // purple / lilac
    Kit(0xFF0EA5E9, 0xFF0F172A, 0xFFFFFFFF), // sky / navy
    Kit(0xFFF59E0B, 0xFF111827, 0xFF111827), // amber / black
  ];
}

class Team {
  Team({
    required this.id,
    required this.name,
    required this.formation,
    required this.players,
    required this.lineup,
    required this.bench,
    required this.kit,
    int? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch;

  String id;
  String name;
  String formation;

  /// Whole squad (starting XI + substitutes).
  List<Player> players;

  /// One entry per formation slot; null means an empty slot.
  List<String?> lineup;

  /// Player ids sitting on the bench, in display order.
  List<String> bench;

  Kit kit;
  int updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'formation': formation,
        'players': players.map((p) => p.toJson()).toList(),
        'lineup': lineup,
        'bench': bench,
        'kit': kit.toJson(),
        'updatedAt': updatedAt,
      };

  static Team fromJson(Map<String, dynamic> j) => Team(
        id: j['id'] as String,
        name: (j['name'] ?? '') as String,
        formation: (j['formation'] ?? '433') as String,
        players: ((j['players'] ?? const []) as List)
            .map((e) => Player.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        lineup: ((j['lineup'] ?? const []) as List)
            .map((e) => e as String?)
            .toList(),
        bench: ((j['bench'] ?? const []) as List).map((e) => e as String).toList(),
        kit: Kit.fromJson(Map<String, dynamic>.from((j['kit'] ?? const {}) as Map)),
        updatedAt: (j['updatedAt'] as num?)?.toInt(),
      );

  Team clone() => Team(
        id: id,
        name: name,
        formation: formation,
        players: players.map((p) => p.clone()).toList(),
        lineup: List<String?>.from(lineup),
        bench: List<String>.from(bench),
        kit: kit,
        updatedAt: updatedAt,
      );

  Player? playerById(String? id) {
    if (id == null) return null;
    for (final p in players) {
      if (p.id == id) return p;
    }
    return null;
  }

  int get filledCount => lineup.where((e) => e != null).length;

  int get benchCount => bench.length;

  bool isOnPitch(String playerId) => lineup.contains(playerId);

  /// Moves [playerId] into [slot]. Whoever was in that slot takes the player's
  /// old place (swap), or drops to the bench if the player came from there.
  void placeInSlot(String playerId, int slot) {
    if (slot < 0 || slot >= lineup.length) return;
    final currentSlot = lineup.indexOf(playerId);
    final occupant = lineup[slot];
    if (currentSlot == slot) return;
    if (currentSlot >= 0) {
      lineup[currentSlot] = occupant;
      lineup[slot] = playerId;
      return;
    }
    bench.remove(playerId);
    if (occupant != null) {
      bench.add(occupant);
    }
    lineup[slot] = playerId;
  }

  /// Moves the player in [slot] to the bench.
  void sendToBench(int slot) {
    if (slot < 0 || slot >= lineup.length) return;
    final id = lineup[slot];
    if (id == null) return;
    lineup[slot] = null;
    bench.add(id);
  }

  /// Places [playerId] on the bench at [index] (or swaps with the bench player
  /// already there).
  void placeOnBench(String playerId, int index) {
    final pitchSlot = lineup.indexOf(playerId);
    if (pitchSlot >= 0) {
      lineup[pitchSlot] = null;
    }
    bench.remove(playerId);
    final clamped = index.clamp(0, bench.length);
    final occupant = clamped < bench.length ? bench[clamped] : null;
    bench.insert(clamped, playerId);
    if (pitchSlot >= 0 && occupant != null) {
      lineup[pitchSlot] = occupant;
      bench.remove(occupant);
    }
  }

  /// Adds a player to the squad and drops him on the bench.
  void addPlayer(Player p) {
    players.add(p);
    bench.add(p.id);
    updatedAt = DateTime.now().millisecondsSinceEpoch;
  }

  void removePlayer(String playerId) {
    players.removeWhere((p) => p.id == playerId);
    bench.remove(playerId);
    for (var i = 0; i < lineup.length; i++) {
      if (lineup[i] == playerId) lineup[i] = null;
    }
    updatedAt = DateTime.now().millisecondsSinceEpoch;
  }

  /// Puts a player straight into the first empty slot that matches his
  /// position, else any empty slot, else the bench.
  void autoPlace(String playerId) {
    if (lineup.contains(playerId)) return;
    final player = playerById(playerId);
    if (player == null) return;
    final slots = formationSlots(formation);
    int? target;
    for (var i = 0; i < lineup.length && i < slots.length; i++) {
      if (lineup[i] == null && slots[i].role == player.pos) {
        target = i;
        break;
      }
    }
    if (target == null) {
      for (var i = 0; i < lineup.length; i++) {
        if (lineup[i] == null) {
          target = i;
          break;
        }
      }
    }
    if (target == null) {
      if (!bench.contains(playerId)) bench.add(playerId);
      return;
    }
    bench.remove(playerId);
    lineup[target] = playerId;
  }
}
