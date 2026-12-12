import 'package:xi_lineup/models.dart';

/// Demo squads used by the screenshot tests (photos are AI-generated faces).
String photo(int i) => '/downloads/xi_demo/p${i.toString().padLeft(2, '0')}.jpg';

Team demoTeam() {
  final players = <Player>[
    Player(id: 'a1', name: 'محمد الشناوي', number: 1, pos: PlayerPos.gk, photoPath: photo(6)),
    Player(id: 'a2', name: 'أحمد فتوح', number: 12, pos: PlayerPos.df, photoPath: photo(2)),
    Player(id: 'a3', name: 'محمود متولي', number: 5, pos: PlayerPos.df, photoPath: photo(5)),
    Player(id: 'a4', name: 'ياسر إبراهيم', number: 6, pos: PlayerPos.df, photoPath: photo(9)),
    Player(id: 'a5', name: 'عمر جابر', number: 7, pos: PlayerPos.df, photoPath: photo(11)),
    Player(id: 'a6', name: 'إمام عاشور', number: 8, pos: PlayerPos.mf, photoPath: photo(1)),
    Player(id: 'a7', name: 'مروان عطية', number: 10, pos: PlayerPos.mf, photoPath: photo(4)),
    Player(id: 'a8', name: 'محمد مجدي أفشة', number: 22, pos: PlayerPos.mf, photoPath: photo(7)),
    Player(id: 'a9', name: 'حسين الشحات', number: 14, pos: PlayerPos.fw, photoPath: photo(3)),
    Player(id: 'a10', name: 'وسام أبو علي', number: 9, pos: PlayerPos.fw, photoPath: photo(8)),
    Player(id: 'a11', name: 'رضا سليم', number: 11, pos: PlayerPos.fw, photoPath: photo(10)),
    Player(id: 'a12', name: 'مصطفى شوبير', number: 16, pos: PlayerPos.gk, photoPath: photo(12)),
    Player(id: 'a13', name: 'كريم فؤاد', number: 3, pos: PlayerPos.df),
    Player(id: 'a14', name: 'محمد هاني', number: 2, pos: PlayerPos.df),
    Player(id: 'a15', name: 'طاهر محمد طاهر', number: 17, pos: PlayerPos.mf),
    Player(id: 'a16', name: 'أحمد ريان', number: 20, pos: PlayerPos.fw),
  ];

  return Team(
    id: 'demo',
    name: 'نادي القاهرة',
    formation: '433',
    players: players,
    lineup: [
      'a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8', 'a9', 'a10', 'a11',
    ],
    bench: ['a12', 'a13', 'a14', 'a15', 'a16'],
    kit: const Kit(0xFFD31F2B, 0xFFFFFFFF, 0xFFFFFFFF),
  );
}

Team emptyTeam() => Team(
      id: 'empty',
      name: 'فريق الشباب',
      formation: '433',
      players: const [],
      lineup: List<String?>.filled(11, null),
      bench: const [],
      kit: const Kit(0xFF1D4ED8, 0xFFFFFFFF, 0xFFFFFFFF),
    );
