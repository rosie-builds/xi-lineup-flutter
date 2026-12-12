import 'dart:math';

import 'package:flutter/material.dart';

import '../i18n.dart';
import '../models.dart';
import '../theme.dart';
import 'lineup_pitch.dart';

String longDate(DateTime d, bool ar) {
  if (ar) {
    const days = ['الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    return '${days[d.weekday % 7]} ${d.day} ${months[d.month - 1]} ${d.year}';
  }
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

/// The shareable matchday poster: 1080 x 1350, ready for stories and chats.
class MatchdayPoster extends StatelessWidget {
  const MatchdayPoster({
    super.key,
    required this.team,
    required this.ar,
    this.date,
    this.width = 1080,
    this.height = 1350,
  });

  final Team team;
  final bool ar;
  final DateTime? date;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l = L(ar);
    final when = date ?? DateTime.now();
    final formation = formationFor(team.formation);
    final xi = [
      for (final id in team.lineup) team.playerById(id),
    ].whereType<Player>().toList();

    return Directionality(
      textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
        width: width,
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B1A12), Color(0xFF07110C), Color(0xFF050C08)],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _PosterBackdrop())),
            Padding(
              padding: EdgeInsets.all(width * 0.042),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(l, formation, when),
                  SizedBox(height: width * 0.028),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 1 / 1.44,
                              child: StaticPitch(
                                team: team,
                                tokenSize: width * 0.066,
                                aspect: 1.44,
                                ar: ar,
                                corner: 26,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: width * 0.028),
                        SizedBox(
                          width: width * 0.29,
                          child: _lineupList(l, formation, xi),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: width * 0.016),
                  _footer(l, when),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _header(L l, Formation formation, DateTime when) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: width * 0.098,
          height: width * 0.098,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(width * 0.026),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [XI.accent, Color(0xFF128A4A)],
            ),
            boxShadow: [
              BoxShadow(color: XI.accent.withValues(alpha: 0.35), blurRadius: 30, offset: const Offset(0, 8)),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            'XI',
            style: TextStyle(
              fontFamily: 'Anton',
              fontSize: width * 0.045,
              height: 1,
              letterSpacing: 1,
              color: const Color(0xFF04140B),
            ),
          ),
        ),
        SizedBox(width: width * 0.026),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                team.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'ElMessiri',
                  fontSize: width * 0.052,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: XI.ink,
                ),
              ),
              SizedBox(height: width * 0.008),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: width * 0.014, vertical: width * 0.004),
                    decoration: BoxDecoration(
                      color: XI.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(width * 0.01),
                      border: Border.all(color: XI.gold.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      formation.label,
                      style: TextStyle(
                        fontFamily: 'Anton',
                        fontSize: width * 0.024,
                        letterSpacing: 0.6,
                        color: XI.gold,
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.016),
                  Flexible(
                    child: Text(
                      longDate(when, ar),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'ElMessiri',
                        fontSize: width * 0.022,
                        color: XI.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _lineupList(L l, Formation formation, List<Player> xi) {
    final slots = formation.slots;
    final bench = [for (final id in team.bench) team.playerById(id)].whereType<Player>().toList();
    final rowGap = width * 0.011;

    Widget row(Player p, String tag, {bool muted = false}) {
      return Padding(
        padding: EdgeInsets.only(bottom: rowGap),
        child: Row(
          children: [
            SizedBox(
              width: width * 0.036,
              child: Text(
                '${p.number}',
                style: TextStyle(
                  fontFamily: 'Anton',
                  fontSize: width * (muted ? 0.019 : 0.023),
                  color: muted ? XI.muted : XI.gold,
                ),
              ),
            ),
            SizedBox(width: width * 0.008),
            Expanded(
              child: Text(
                p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'ElMessiri',
                  fontSize: width * (muted ? 0.019 : 0.0215),
                  height: 1.25,
                  color: muted ? XI.muted : XI.ink,
                ),
              ),
            ),
            Text(
              tag,
              style: TextStyle(
                fontFamily: 'Anton',
                fontSize: width * 0.014,
                letterSpacing: 0.5,
                color: muted ? XI.muted.withValues(alpha: 0.7) : XI.muted,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.startingXI,
          style: TextStyle(
            fontFamily: 'ElMessiri',
            fontSize: width * 0.024,
            fontWeight: FontWeight.w700,
            color: XI.ink,
          ),
        ),
        SizedBox(height: width * 0.006),
        Container(width: width * 0.07, height: 2, color: XI.accent),
        SizedBox(height: width * 0.014),
        for (var i = 0; i < team.lineup.length; i++)
          if (team.playerById(team.lineup[i]) != null)
            row(
              team.playerById(team.lineup[i])!,
              slots.length > i ? slots[i].role.code : '',
            ),
        if (xi.isEmpty)
          Text(
            '—',
            style: TextStyle(fontFamily: 'ElMessiri', fontSize: width * 0.024, color: XI.muted),
          ),
        const Spacer(),
        if (bench.isNotEmpty) ...[
          Text(
            l.bench,
            style: TextStyle(
              fontFamily: 'ElMessiri',
              fontSize: width * 0.021,
              fontWeight: FontWeight.w700,
              color: XI.muted,
            ),
          ),
          SizedBox(height: width * 0.010),
          for (final p in bench) row(p, p.pos.code, muted: true),
        ],
        const Spacer(),
        Row(
          children: [
            Container(
              width: width * 0.030,
              height: width * 0.030,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(team.kit.primary), Color(team.kit.secondary)],
                  stops: const [0.55, 0.55],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
              ),
            ),
            SizedBox(width: width * 0.010),
            Text(
              ar ? '${team.players.length} لاعب' : '${team.players.length} players',
              style: TextStyle(
                fontFamily: 'ElMessiri',
                fontSize: width * 0.018,
                color: XI.muted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _footer(L l, DateTime when) {
    return Row(
      children: [
        Text(
          'XI LINEUP',
          style: TextStyle(
            fontFamily: 'Anton',
            fontSize: width * 0.020,
            letterSpacing: 4,
            color: XI.muted.withValues(alpha: 0.9),
          ),
        ),
        const Spacer(),
        Container(width: width * 0.05, height: 1, color: XI.line),
        SizedBox(width: width * 0.014),
        Text(
          ar ? 'التشكيلة XI' : 'XI · ${longDate(when, ar)}',
          style: TextStyle(
            fontFamily: 'ElMessiri',
            fontSize: width * 0.019,
            color: XI.muted,
          ),
        ),
      ],
    );
  }
}

class _PosterBackdrop extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Floodlight glow behind the pitch.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, -0.35),
          radius: 0.85,
          colors: [const Color(0xFF1E7A44).withValues(alpha: 0.35), Colors.transparent],
          stops: const [0.0, 1.0],
        ).createShader(rect),
    );
    // Faint diagonal pinstripes.
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.022)
      ..strokeWidth = 2;
    final step = size.width * 0.055;
    for (var x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), line);
    }
    // Oversized watermark.
    final tp = TextPainter(
      text: TextSpan(
        text: 'XI',
        style: TextStyle(
          fontFamily: 'Anton',
          fontSize: size.width * 0.62,
          color: Colors.white.withValues(alpha: 0.012),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(size.width * 0.42, size.height * 0.70));
    // Vignette.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 0.95,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.45)],
          stops: const [0.55, 1.0],
        ).createShader(rect),
    );
    // Gold hairline frame.
    canvas.drawRect(
      rect.deflate(size.width * 0.018),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFFE7C36A).withValues(alpha: 0.28),
    );
    // Corner ticks.
    final tick = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0xFFE7C36A).withValues(alpha: 0.5);
    final inset = size.width * 0.018;
    final len = size.width * 0.045;
    canvas.drawLine(Offset(inset, inset + len), Offset(inset, inset), tick);
    canvas.drawLine(Offset(inset, inset), Offset(inset + len, inset), tick);
    canvas.drawLine(Offset(size.width - inset - len, size.height - inset), Offset(size.width - inset, size.height - inset), tick);
    canvas.drawLine(Offset(size.width - inset, size.height - inset), Offset(size.width - inset, size.height - inset - len), tick);
    assert(size.width > 0);
    assert(min(size.width, size.height) > 0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
