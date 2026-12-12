import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/jersey.dart';
import '../widgets/lineup_pitch.dart';
import '../widgets/player_token.dart';
import 'player_editor.dart';
import 'poster_screen.dart';
import 'squad_screen.dart';

class LineupScreen extends StatelessWidget {
  const LineupScreen({super.key, required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final team = app.teamById(teamId);
    if (team == null) {
      return const Scaffold(backgroundColor: XI.bg);
    }
    final l = app.l;
    return Scaffold(
      backgroundColor: XI.bg,
      appBar: AppBar(
        titleSpacing: 4,
        title: InkWell(
          onTap: () => _rename(context, app, team),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    team.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'ElMessiri',
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.edit_outlined, size: 15, color: XI.muted),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: app.toggleLang,
            child: Text(
              app.isAr ? 'EN' : 'ع',
              style: const TextStyle(
                fontFamily: 'ElMessiri',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: XI.ink,
              ),
            ),
          ),
          IconButton(
            tooltip: l.squad,
            onPressed: () => _openSquad(context),
            icon: const Icon(Icons.groups_2_outlined),
          ),
          IconButton(
            tooltip: l.poster,
            onPressed: () => _openPoster(context),
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Column(
            children: [
              _FormationBar(team: team),
              const SizedBox(height: 8),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    const aspect = 1.38;
                    final maxW = c.maxWidth;
                    final maxH = c.maxHeight;
                    final w = maxW < maxH / aspect ? maxW : maxH / aspect;
                    return Center(
                      child: SizedBox(
                        width: w,
                        height: w * aspect,
                        child: LineupPitch(
                          team: team,
                          ar: app.isAr,
                          onDrop: (slot, playerId) {
                            team.placeInSlot(playerId, slot);
                            app.touch(team);
                          },
                          onSlotTap: (slot) => _pickForSlot(context, app, team, slot),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              _BenchStrip(team: team),
              const SizedBox(height: 8),
              _BottomActions(team: team),
            ],
          ),
        ),
      ),
    );
  }

  void _openSquad(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SquadScreen(teamId: teamId)),
    );
  }

  void _openPoster(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PosterScreen(teamId: teamId)),
    );
  }

  Future<void> _pickForSlot(BuildContext context, AppState app, Team team, int slot) async {
    final l = app.l;
    final benchPlayers = [
      for (final id in team.bench) team.playerById(id),
    ].whereType<Player>().toList();

    if (benchPlayers.isEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PlayerEditorScreen(teamId: team.id, startInXI: true, slot: slot)),
      );
      return;
    }

    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: XI.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        final ar = app.isAr;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Text(
                      l.selectPlayer,
                      style: const TextStyle(
                        fontFamily: 'ElMessiri',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => Navigator.of(ctx).push(
                        MaterialPageRoute(
                          builder: (_) => PlayerEditorScreen(
                            teamId: team.id,
                            startInXI: true,
                            slot: slot,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                      label: Text(
                        l.addPlayer,
                        style: const TextStyle(fontFamily: 'ElMessiri', fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: benchPlayers.length,
                  itemBuilder: (_, i) {
                    final p = benchPlayers[i];
                    return ListTile(
                      leading: PhotoAvatar(path: p.photoPath, size: 38, ring: 1.5),
                      title: Text(
                        p.name,
                        style: const TextStyle(fontFamily: 'ElMessiri', fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${p.number} · ${p.pos.short(ar)}',
                        style: const TextStyle(fontFamily: 'ElMessiri', color: XI.muted, fontSize: 12),
                      ),
                      trailing: PosBadge(pos: p.pos, ar: ar, compact: true),
                      onTap: () => Navigator.of(ctx).pop(p.id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (picked != null) {
      team.placeInSlot(picked, slot);
      app.touch(team);
    }
  }

  Future<void> _rename(BuildContext context, AppState app, Team team) async {
    final l = app.l;
    final controller = TextEditingController(text: team.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: XI.surface2,
        title: Text(l.renameTeam, style: const TextStyle(fontFamily: 'ElMessiri')),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(fontFamily: 'ElMessiri'),
          decoration: InputDecoration(hintText: l.teamName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.cancel, style: const TextStyle(fontFamily: 'ElMessiri', color: XI.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(l.save, style: const TextStyle(fontFamily: 'ElMessiri')),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      team.name = name;
      app.touch(team);
    }
  }
}

class _FormationBar extends StatelessWidget {
  const _FormationBar({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l;
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: Row(
              children: [
                const Icon(Icons.grid_view_rounded, size: 15, color: XI.muted),
                const SizedBox(width: 5),
                Text(
                  l.formation,
                  style: const TextStyle(fontFamily: 'ElMessiri', fontSize: 12.5, color: XI.muted),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kFormations.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (_, i) {
                final f = kFormations[i];
                final selected = f.key == team.formation;
                return GestureDetector(
                  onTap: () => app.changeFormation(team, f.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                    decoration: BoxDecoration(
                      color: selected ? XI.accent : XI.surface,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: selected ? XI.accent : XI.line),
                    ),
                    child: Text(
                      f.label,
                      style: TextStyle(
                        fontFamily: 'Anton',
                        fontSize: 13,
                        letterSpacing: 0.4,
                        color: selected ? const Color(0xFF04140B) : XI.ink,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          _KitButton(team: team),
        ],
      ),
    );
  }
}

class _KitButton extends StatelessWidget {
  const _KitButton({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showKits(context),
      child: Container(
        width: 42,
        height: 34,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: XI.line),
          gradient: LinearGradient(
            colors: [Color(team.kit.primary), Color(team.kit.secondary)],
            stops: const [0.5, 0.5],
          ),
        ),
      ),
    );
  }

  void _showKits(BuildContext context) {
    final app = AppScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: XI.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                app.l.kit,
                style: const TextStyle(
                  fontFamily: 'ElMessiri',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final kit in Kit.presets)
                    GestureDetector(
                      onTap: () {
                        team.kit = kit;
                        app.touch(team);
                        Navigator.of(ctx).pop();
                      },
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: kit.primary == team.kit.primary ? XI.accent : XI.line,
                            width: kit.primary == team.kit.primary ? 2.5 : 1,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(kit.primary), Color(kit.primary), Color(kit.secondary)],
                            stops: const [0, 0.6, 0.6],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _BenchStrip extends StatelessWidget {
  const _BenchStrip({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l;
    final bench = [for (final id in team.bench) team.playerById(id)].whereType<Player>().toList();

    return Container(
      height: 112,
      decoration: BoxDecoration(
        color: XI.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: XI.line),
      ),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: DragTarget<String>(
        onWillAcceptWithDetails: (_) => true,
        onAcceptWithDetails: (d) {
          team.placeOnBench(d.data, team.bench.length);
          app.touch(team);
        },
        builder: (context, candidate, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    l.bench,
                    style: const TextStyle(
                      fontFamily: 'ElMessiri',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: XI.muted,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: XI.surface2,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${bench.length}',
                      style: const TextStyle(
                        fontFamily: 'Anton',
                        fontSize: 11,
                        color: XI.muted,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (team.filledCount < 11)
                    Text(
                      l.missingCount(11 - team.filledCount),
                      style: const TextStyle(
                        fontFamily: 'ElMessiri',
                        fontSize: 11.5,
                        color: XI.gold,
                      ),
                    )
                  else
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, size: 13, color: XI.accent),
                        const SizedBox(width: 4),
                        Text(
                          l.xiReady,
                          style: const TextStyle(
                            fontFamily: 'ElMessiri',
                            fontSize: 11.5,
                            color: XI.accent,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Expanded(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: bench.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    if (i == bench.length) {
                      return _AddChip(onTap: () => _addPlayer(context));
                    }
                    final p = bench[i];
                    return DragTarget<String>(
                      onWillAcceptWithDetails: (d) => d.data != p.id,
                      onAcceptWithDetails: (d) {
                        team.placeOnBench(d.data, i);
                        app.touch(team);
                      },
                      builder: (context, candidate, _) {
                        return Draggable<String>(
                          data: p.id,
                          dragAnchorStrategy: pointerDragAnchorStrategy,
                          feedback: Material(
                            type: MaterialType.transparency,
                            child: PlayerToken(player: p, kit: team.kit, size: 56, ar: app.isAr),
                          ),
                          childWhenDragging: Opacity(
                            opacity: 0.35,
                            child: BenchChip(player: p, kit: team.kit, ar: app.isAr),
                          ),
                          child: GestureDetector(
                            onTap: () => _editPlayer(context, p),
                            onLongPress: () {
                              team.autoPlace(p.id);
                              app.touch(team);
                            },
                            child: BenchChip(player: p, kit: team.kit, ar: app.isAr),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _addPlayer(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlayerEditorScreen(teamId: team.id)),
    );
  }

  void _editPlayer(BuildContext context, Player p) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlayerEditorScreen(teamId: team.id, playerId: p.id)),
    );
  }
}

class _AddChip extends StatelessWidget {
  const _AddChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 78,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white.withValues(alpha: 0.03),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_rounded, size: 22, color: XI.muted),
            const SizedBox(height: 2),
            Text(
              l.addPlayer,
              style: const TextStyle(
                fontFamily: 'ElMessiri',
                fontSize: 10.5,
                color: XI.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SquadScreen(teamId: team.id)),
            ),
            icon: const Icon(Icons.groups_2_outlined, size: 19),
            label: Text(
              l.squad,
              style: const TextStyle(
                fontFamily: 'ElMessiri',
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: XI.ink,
              side: const BorderSide(color: XI.line),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PosterScreen(teamId: team.id)),
            ),
            icon: const Icon(Icons.ios_share_rounded, size: 19),
            label: Text(
              l.poster,
              style: const TextStyle(
                fontFamily: 'ElMessiri',
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: XI.accent,
              foregroundColor: const Color(0xFF04140B),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ],
    );
  }
}
