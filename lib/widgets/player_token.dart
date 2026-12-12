import 'dart:math';

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import 'jersey.dart';

/// A player as he stands on the pitch: photo, shirt with his number, name tag.
class PlayerToken extends StatelessWidget {
  const PlayerToken({
    super.key,
    required this.player,
    required this.kit,
    this.size = 58,
    this.ar = true,
    this.dimmed = false,
    this.striped = false,
    this.nameAbove = false,
    this.showName = true,
  });

  final Player player;
  final Kit kit;
  final double size;
  final bool ar;
  final bool dimmed;
  final bool striped;

  /// Puts the name tag above the player instead of below, so players standing
  /// side by side on the same line do not overlap their names.
  final bool nameAbove;

  /// Off for tiny thumbnails, where the name would just be noise.
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final s = size;
    final hasPhoto = player.photoPath != null && player.photoPath!.isNotEmpty;
    return Opacity(
      opacity: dimmed ? 0.35 : 1,
      child: SizedBox(
        width: s,
        height: s * 1.36,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: hasPhoto ? s * 0.30 : s * 0.02,
              left: s * 0.07,
              right: s * 0.07,
              height: s * 0.80,
              child: CustomPaint(
                painter: JerseyPainter(
                  kit: kit,
                  number: player.number,
                  striped: striped,
                  numberScale: 0.42,
                ),
              ),
            ),
            if (hasPhoto)
              Positioned(
                top: 0,
                child: PhotoAvatar(
                  path: player.photoPath,
                  size: s * 0.58,
                  ring: max(1.6, s * 0.035),
                ),
              ),
            if (showName)
              Positioned(
              bottom: nameAbove ? null : 0,
              top: nameAbove ? -s * 0.24 : null,
              left: -s * 0.55,
              right: -s * 0.55,
              child: Text(
                player.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'ElMessiri',
                  fontSize: s * 0.188,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  shadows: const [
                    Shadow(color: Colors.black87, blurRadius: 4, offset: Offset(0, 1)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A position marker shown while a slot is still empty.
class EmptySlotToken extends StatelessWidget {
  const EmptySlotToken({
    super.key,
    required this.role,
    required this.ar,
    this.size = 58,
    this.highlight = false,
  });

  final PlayerPos role;
  final bool ar;
  final double size;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: size * 0.66,
            height: size * 0.66,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: highlight ? 0.22 : 0.10),
              border: Border.all(
                color: Colors.white.withValues(alpha: highlight ? 0.9 : 0.45),
                width: 1.4,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.add_rounded,
              size: size * 0.34,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          SizedBox(height: size * 0.05),
          Text(
            role.short(ar),
            style: TextStyle(
              fontFamily: 'ElMessiri',
              fontSize: size * 0.185,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.75),
              shadows: const [Shadow(color: Colors.black54, blurRadius: 3)],
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact bench chip: small shirt, number, name.
class BenchChip extends StatelessWidget {
  const BenchChip({
    super.key,
    required this.player,
    required this.kit,
    this.ar = true,
    this.width = 78,
  });

  final Player player;
  final Kit kit;
  final bool ar;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [XI.surface2, XI.surface],
        ),
        border: Border.all(color: XI.line),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 30,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (player.photoPath != null && player.photoPath!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 2),
                    child: PhotoAvatar(path: player.photoPath, size: 20, ring: 1.2),
                  ),
                SizedBox(
                  width: 26,
                  height: 30,
                  child: CustomPaint(
                    painter: JerseyPainter(kit: kit, number: player.number, numberScale: 0.55),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            player.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'ElMessiri',
              fontSize: 11,
              height: 1.05,
              fontWeight: FontWeight.w700,
              color: XI.ink,
            ),
          ),
          Text(
            player.pos.short(ar),
            style: const TextStyle(
              fontFamily: 'ElMessiri',
              fontSize: 9,
              height: 1.05,
              color: XI.muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// A dashed empty bench slot.
class EmptyBenchSlot extends StatelessWidget {
  const EmptyBenchSlot({super.key, this.width = 78, this.label = ''});

  final double width;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 68,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white.withValues(alpha: 0.03),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'ElMessiri',
          fontSize: 11,
          color: XI.muted,
        ),
      ),
    );
  }
}

/// Legend shown on the squad screen.
class PosBadge extends StatelessWidget {
  const PosBadge({super.key, required this.pos, required this.ar, this.compact = false});

  final PlayerPos pos;
  final bool ar;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = switch (pos) {
      PlayerPos.gk => const Color(0xFFF2B33D),
      PlayerPos.df => const Color(0xFF4DA3FF),
      PlayerPos.mf => const Color(0xFF2FD37B),
      PlayerPos.fw => const Color(0xFFFF6B6B),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 10, vertical: compact ? 2 : 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        compact ? pos.code : pos.short(ar),
        style: TextStyle(
          fontFamily: 'ElMessiri',
          fontSize: compact ? 10 : 11.5,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
