import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import 'pitch_painter.dart';
import 'player_token.dart';

/// The interactive pitch: formation slots, drag and drop, tap to place.
class LineupPitch extends StatelessWidget {
  const LineupPitch({
    super.key,
    required this.team,
    required this.ar,
    required this.onDrop,
    this.onSlotTap,
    this.tokenSize = 56,
    this.aspect = 1.38,
  });

  final Team team;
  final bool ar;
  final void Function(int slot, String playerId) onDrop;
  final void Function(int slot)? onSlotTap;
  final double tokenSize;
  final double aspect;

  @override
  Widget build(BuildContext context) {
    final slots = formationSlots(team.formation);
    final above = nameAboveFlags(slots);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final size = Size(width, width * aspect);
        final tokenH = tokenSize * 1.36;
        return SizedBox(
          width: size.width,
          height: size.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(painter: PitchPainter()),
              ),
              for (var i = 0; i < slots.length; i++)
                _slot(size, slots[i], i, tokenH, above[i]),
            ],
          ),
        );
      },
    );
  }

  Widget _slot(Size size, Slot slot, int index, double tokenH, bool nameAbove) {
    final left = (slot.x * size.width - tokenSize / 2).clamp(-10.0, size.width - tokenSize + 10);
    final top = (slot.y * size.height - tokenH / 2).clamp(-6.0, size.height - tokenH + 6);
    final player = team.playerById(team.lineup[index]);

    Widget content = DragTarget<String>(
      onWillAcceptWithDetails: (d) => d.data != team.lineup[index],
      onAcceptWithDetails: (d) => onDrop(index, d.data),
      builder: (context, candidate, rejected) {
        final hot = candidate.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hot ? XI.accent.withValues(alpha: 0.18) : Colors.transparent,
            border: hot ? Border.all(color: XI.accent, width: 2) : null,
          ),
          child: player == null
              ? GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onSlotTap == null ? null : () => onSlotTap!(index),
                  child: EmptySlotToken(role: slot.role, ar: ar, size: tokenSize, highlight: hot),
                )
              : GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onSlotTap == null ? null : () => onSlotTap!(index),
                  child: Draggable<String>(
                    data: player.id,
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    feedback: Material(
                      type: MaterialType.transparency,
                      child: Transform.scale(
                        scale: 1.12,
                        child: PlayerToken(
                          player: player,
                          kit: team.kit,
                          size: tokenSize,
                          ar: ar,
                        ),
                      ),
                    ),
                    childWhenDragging: PlayerToken(
                      player: player,
                      kit: team.kit,
                      size: tokenSize,
                      ar: ar,
                      dimmed: true,
                    ),
                    child: PlayerToken(
                      player: player,
                      kit: team.kit,
                      size: tokenSize,
                      ar: ar,
                      nameAbove: nameAbove,
                    ),
                  ),
                ),
        );
      },
    );

    return Positioned(left: left, top: top, width: tokenSize, height: tokenH, child: content);
  }
}

/// Non-interactive pitch used in the poster, thumbnails and previews.
class StaticPitch extends StatelessWidget {
  const StaticPitch({
    super.key,
    required this.team,
    this.tokenSize = 56,
    this.aspect = 1.38,
    this.ar = true,
    this.corner = 20,
    this.showNames = true,
  });

  final Team team;
  final double tokenSize;
  final double aspect;
  final bool ar;
  final double corner;
  final bool showNames;

  @override
  Widget build(BuildContext context) {
    final slots = formationSlots(team.formation);
    final above = nameAboveFlags(slots);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = width * aspect;
        final tokenH = tokenSize * 1.36;
        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: CustomPaint(painter: PitchPainter(corner: corner))),
              for (var i = 0; i < slots.length; i++)
                if (team.playerById(team.lineup[i]) != null)
                  Positioned(
                    left: (slots[i].x * width - tokenSize / 2).clamp(-10.0, width - tokenSize + 10),
                    top: (slots[i].y * height - tokenH / 2).clamp(-6.0, height - tokenH + 2),
                    width: tokenSize,
                    height: tokenH,
                    child: PlayerToken(
                      player: team.playerById(team.lineup[i])!,
                      kit: team.kit,
                      size: tokenSize,
                      ar: ar,
                      nameAbove: above[i],
                      showName: showNames,
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

/// Flags the second player of every side-by-side pair so his name tag moves
/// above him and the two names do not sit on top of each other.
List<bool> nameAboveFlags(List<Slot> slots) {
  final flags = List<bool>.filled(slots.length, false);
  for (var i = 0; i < slots.length; i++) {
    for (var j = 0; j < i; j++) {
      if ((slots[i].y - slots[j].y).abs() < 0.02 &&
          (slots[i].x - slots[j].x).abs() < 0.32) {
        flags[i] = !flags[j];
        break;
      }
    }
  }
  return flags;
}
