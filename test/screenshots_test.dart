import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xi_lineup/main.dart';
import 'package:xi_lineup/models.dart';
import 'package:xi_lineup/store.dart';
import 'package:xi_lineup/widgets/poster.dart';

import 'demo_data.dart';

const _outDir = 'screenshots';

Future<void> _loadFont(String family, String path) async {
  final bytes = await File(path).readAsBytes();
  final loader = FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

Future<void> _loadFonts() async {
  await _loadFont('ElMessiri', 'assets/fonts/ElMessiri.ttf');
  await _loadFont('Anton', 'assets/fonts/Anton-Regular.ttf');
  final root = Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/sdk/flutter';
  final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    await _loadFont('MaterialIcons', icons.path);
  } else {
    // ignore: avoid_print
    print('MaterialIcons font not found at ${icons.path}');
  }
}

Future<void> _settle(WidgetTester tester) async {
  // ignore: avoid_print
  print('settle: pump');
  await tester.pumpAndSettle(const Duration(milliseconds: 120));
  // ignore: avoid_print
  print('settle: precache');
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump();
  }
}

Future<void> _back(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pumpAndSettle();
}

Future<void> _shot(WidgetTester tester, GlobalKey key, String name) async {
  // ignore: avoid_print
  print('shot $name');
  final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2.5));
  final data = await tester.runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
  final dir = Directory(_outDir)..createSync(recursive: true);
  File('${dir.path}/$name').writeAsBytesSync(data!.buffer.asUint8List());
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('walk the app and save screenshots', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final store = MemoryTeamStore(teams: [demoTeam(), emptyTeam()]);
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: XIApp(store: store)));
    await _settle(tester);
    await _shot(tester, key, '01_teams_home.png');

    // Empty pitch.
    await tester.tap(find.text('فريق الشباب'));
    await tester.pumpAndSettle();
    await _settle(tester);
    await _shot(tester, key, '02_empty_pitch.png');
    await _back(tester);

    // Filled lineup.
    await tester.tap(find.text('نادي القاهرة'));
    await _settle(tester);
    await _shot(tester, key, '03_lineup_filled.png');

    // Squad list.
    await tester.tap(find.text('قائمة اللاعبين').first);
    await _settle(tester);
    await _shot(tester, key, '04_squad_list.png');
    await _back(tester);

    // Poster preview screen.
    await tester.tap(find.text('بوستر التشكيلة').first);
    await _settle(tester);
    await _shot(tester, key, '05_poster_screen.png');
    await _back(tester);

    // English switch on the lineup screen.
    await tester.tap(find.text('EN').first);
    await _settle(tester);
    await _shot(tester, key, '06_lineup_english.png');
  });

  testWidgets('render the exported poster at 1080x1350', (tester) async {
    tester.view.physicalSize = const Size(1080, 1350);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    final team = demoTeam();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Center(child: MatchdayPoster(team: team, ar: true)),
        ),
      ),
    );
    await _settle(tester);

    final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 1.0));
    final data = await tester.runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
    final dir = Directory(_outDir)..createSync(recursive: true);
    File('${dir.path}/07_poster_export.png').writeAsBytesSync(data!.buffer.asUint8List());
    expect(image!.width, 1080);
    expect(image.height, 1350);
  });

  testWidgets('poster export path produces png bytes', (tester) async {
    tester.view.physicalSize = const Size(1080, 1350);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    final team = demoTeam();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          home: Center(child: MatchdayPoster(team: team, ar: false)),
        ),
      ),
    );
    await _settle(tester);
    final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 1.0));
    final data = await tester.runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
    expect(data!.lengthInBytes, greaterThan(20000));
    expect(team.players, isNotEmpty);
    expect(Kit.presets.length, greaterThan(4));
  });
}
