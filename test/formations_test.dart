import 'package:flutter_test/flutter_test.dart';
import 'package:xi_lineup/formations.dart';
import 'package:xi_lineup/models.dart';

Team _team() {
  final players = <Player>[
    Player(id: 'gk', name: 'GK One', number: 1, pos: PlayerPos.gk),
    Player(id: 'd1', name: 'Def One', number: 2, pos: PlayerPos.df),
    Player(id: 'd2', name: 'Def Two', number: 3, pos: PlayerPos.df),
    Player(id: 'd3', name: 'Def Three', number: 4, pos: PlayerPos.df),
    Player(id: 'd4', name: 'Def Four', number: 5, pos: PlayerPos.df),
    Player(id: 'm1', name: 'Mid One', number: 6, pos: PlayerPos.mf),
    Player(id: 'm2', name: 'Mid Two', number: 7, pos: PlayerPos.mf),
    Player(id: 'm3', name: 'Mid Three', number: 8, pos: PlayerPos.mf),
    Player(id: 'f1', name: 'Fwd One', number: 9, pos: PlayerPos.fw),
    Player(id: 'f2', name: 'Fwd Two', number: 10, pos: PlayerPos.fw),
    Player(id: 'f3', name: 'Fwd Three', number: 11, pos: PlayerPos.fw),
    Player(id: 'sub1', name: 'Sub One', number: 12, pos: PlayerPos.mf),
  ];
  return Team(
    id: 't',
    name: 'Test',
    formation: '433',
    players: players,
    lineup: List<String?>.from(['gk', 'd1', 'd2', 'd3', 'd4', 'm1', 'm2', 'm3', 'f1', 'f2', 'f3']),
    bench: ['sub1'],
    kit: Kit.presets.first,
  );
}

void main() {
  group('formations', () {
    test('every formation has eleven slots and a goalkeeper', () {
      for (final f in kFormations) {
        expect(f.slots.length, 11, reason: f.key);
        expect(f.slots.where((s) => s.role == PlayerPos.gk).length, 1, reason: f.key);
        for (final s in f.slots) {
          expect(s.x, inInclusiveRange(0, 1));
          expect(s.y, inInclusiveRange(0, 1));
        }
      }
    });

    test('unknown formation falls back to the first one', () {
      expect(formationFor('nope').key, kFormations.first.key);
    });

    test('remap keeps the same eleven and the keeper in goal', () {
      final team = _team();
      final positions = {for (final p in team.players) p.id: p.pos};
      final oldSlots = formationSlots(team.formation);
      for (final target in kFormations) {
        final remapped = remapLineup(
          oldSlots: oldSlots,
          oldLineup: team.lineup,
          newSlots: target.slots,
          posOf: (id) => positions[id]!,
        );
        expect(remapped.whereType<String>().length, 11, reason: target.key);
        expect(remapped.toSet().length, 11, reason: 'no duplicates in ${target.key}');
        final gkIndex = target.slots.indexWhere((s) => s.role == PlayerPos.gk);
        expect(remapped[gkIndex], 'gk', reason: 'keeper stays in goal for ${target.key}');
        // Every defender that fits in a defensive slot must be in one; a shape
        // with fewer defensive slots than defenders has to spill one elsewhere.
        final dfSlots = target.slots.where((s) => s.role == PlayerPos.df).length;
        final defendersOnPitch = [
          for (var i = 0; i < target.slots.length; i++)
            if (target.slots[i].role == PlayerPos.df) remapped[i],
        ].where((id) => positions[id] == PlayerPos.df).length;
        expect(
          defendersOnPitch,
          dfSlots < 4 ? dfSlots : 4,
          reason: '${target.key} defenders in defensive slots',
        );
      }
    });

    test('remap fills what it can when the squad is short', () {
      final remapped = remapLineup(
        oldSlots: formationSlots('433'),
        oldLineup: ['gk', null, null, null, null, 'm1', null, null, 'f1', null, null],
        newSlots: formationSlots('442'),
        posOf: (id) => id == 'gk' ? PlayerPos.gk : (id == 'm1' ? PlayerPos.mf : PlayerPos.fw),
      );
      expect(remapped.whereType<String>().toList(), unorderedEquals(['gk', 'm1', 'f1']));
    });
  });

  group('lineup moves', () {
    test('swapping two players on the pitch keeps the eleven intact', () {
      final team = _team();
      team.placeInSlot('f1', 0);
      expect(team.lineup[0], 'f1');
      expect(team.lineup[8], 'gk');
      expect(team.filledCount, 11);
    });

    test('a bench player takes a slot and the occupant drops to the bench', () {
      final team = _team();
      team.placeInSlot('sub1', 5);
      expect(team.lineup[5], 'sub1');
      expect(team.bench.contains('m1'), isTrue);
      expect(team.filledCount, 11);
    });

    test('sending a player to the bench empties his slot', () {
      final team = _team();
      team.sendToBench(9);
      expect(team.lineup[9], isNull);
      expect(team.bench.contains('f2'), isTrue);
      expect(team.filledCount, 10);
    });

    test('autoPlace prefers the first empty slot of his position', () {
      final team = _team();
      team.sendToBench(5);
      team.sendToBench(6);
      team.autoPlace('m1');
      expect(team.lineup[5], 'm1');
      expect(team.bench.contains('m1'), isFalse);
    });

    test('removing a player clears his slot and his bench spot', () {
      final team = _team();
      team.removePlayer('d2');
      expect(team.lineup.contains('d2'), isFalse);
      expect(team.lineup[2], isNull);
      expect(team.players.length, 11);
      team.removePlayer('sub1');
      expect(team.bench, isEmpty);
    });

    test('json round trip keeps the lineup and bench', () {
      final team = _team();
      final back = Team.fromJson(team.toJson());
      expect(back.lineup, team.lineup);
      expect(back.bench, team.bench);
      expect(back.players.length, team.players.length);
      expect(back.formation, team.formation);
    });
  });
}
