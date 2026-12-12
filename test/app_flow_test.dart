import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xi_lineup/main.dart';
import 'package:xi_lineup/models.dart';
import 'package:xi_lineup/store.dart';
import 'package:xi_lineup/widgets/player_token.dart';

Team _smallTeam() => Team(
      id: 't1',
      name: 'Test XI',
      formation: '433',
      players: [
        Player(id: 'p1', name: 'Player One', number: 1, pos: PlayerPos.gk),
        Player(id: 'p2', name: 'Player Two', number: 2, pos: PlayerPos.df),
        Player(id: 'p3', name: 'Player Three', number: 3, pos: PlayerPos.mf),
      ],
      lineup: List<String?>.filled(11, null),
      bench: ['p1', 'p2', 'p3'],
      kit: Kit.presets.first,
    );

Future<void> _openTeam(WidgetTester tester, Team team) async {
  await tester.pumpWidget(XIApp(store: MemoryTeamStore(teams: [team], lang: 'en')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(team.name));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('drag a bench player onto an empty pitch slot', (tester) async {
    final team = _smallTeam();
    await _openTeam(tester, team);

    final from = tester.getCenter(find.text('Player One'));
    final to = tester.getCenter(find.byType(EmptySlotToken).first);
    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 60));
    await gesture.moveTo(Offset(from.dx, from.dy - 40));
    await tester.pump(const Duration(milliseconds: 60));
    await gesture.moveTo(to);
    await tester.pump(const Duration(milliseconds: 60));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(team.lineup[0], 'p1');
    expect(team.bench.contains('p1'), isFalse);
    expect(find.byType(PlayerToken), findsWidgets);
  });

  testWidgets('changing formation keeps the same eleven', (tester) async {
    final team = _smallTeam();
    for (var i = 0; i < 3; i++) {
      team.placeInSlot('p${i + 1}', i);
    }
    await _openTeam(tester, team);
    await tester.tap(find.text('4-4-2'));
    await tester.pumpAndSettle();
    expect(team.formation, '442');
    expect(team.lineup.whereType<String>().length, 3);
  });

  testWidgets('add a player from the squad screen', (tester) async {
    final team = _smallTeam();
    await _openTeam(tester, team);
    await tester.tap(find.text('Squad').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'New Signing');
    await tester.enterText(find.byType(TextField).at(1), '9');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(team.players.any((p) => p.name == 'New Signing' && p.number == 9), isTrue);
    expect(find.text('New Signing'), findsWidgets);
  });

  testWidgets('language switch flips the app to English strings', (tester) async {
    final team = _smallTeam();
    final store = MemoryTeamStore(teams: [team], lang: 'ar');
    await tester.pumpWidget(XIApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('فرقي'), findsNothing);
    expect(find.text('التشكيلة XI'), findsWidgets);
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('XI Lineup'), findsWidgets);
    expect(find.text('New team'), findsWidgets);
  });
}
