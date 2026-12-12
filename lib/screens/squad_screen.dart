import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/jersey.dart';
import '../widgets/player_token.dart';
import 'player_editor.dart';

class SquadScreen extends StatelessWidget {
  const SquadScreen({super.key, required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final team = app.teamById(teamId);
    if (team == null) return const Scaffold(backgroundColor: XI.bg);
    final l = app.l;
    final ar = app.isAr;
    final formation = formationFor(team.formation);

    return Scaffold(
      backgroundColor: XI.bg,
      appBar: AppBar(
        title: Text(l.squad),
        actions: [
          TextButton(
            onPressed: app.toggleLang,
            child: Text(
              ar ? 'EN' : 'ع',
              style: const TextStyle(
                fontFamily: 'ElMessiri',
                fontWeight: FontWeight.w700,
                color: XI.ink,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PlayerEditorScreen(teamId: team.id)),
        ),
        backgroundColor: XI.accent,
        foregroundColor: const Color(0xFF04140B),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(
          l.addPlayer,
          style: const TextStyle(fontFamily: 'ElMessiri', fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 100),
          children: [
            _Summary(team: team),
            const SizedBox(height: 14),
            if (team.players.isEmpty)
              _EmptySquad()
            else
              for (final p in team.players)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _PlayerTile(team: team, player: p, formation: formation),
                ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [XI.surface2, XI.surface],
        ),
        border: Border.all(color: XI.line),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                team.name,
                style: const TextStyle(
                  fontFamily: 'ElMessiri',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${l.formation} ${formationFor(team.formation).label}',
                style: const TextStyle(fontFamily: 'ElMessiri', fontSize: 12.5, color: XI.muted),
              ),
            ],
          ),
          const Spacer(),
          _Stat(value: '${team.filledCount}/11', label: l.startingXI),
          const SizedBox(width: 18),
          _Stat(value: '${team.benchCount}', label: l.bench),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Anton',
            fontSize: 22,
            color: XI.accent,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontFamily: 'ElMessiri', fontSize: 10.5, color: XI.muted),
        ),
      ],
    );
  }
}

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({required this.team, required this.player, required this.formation});

  final Team team;
  final Player player;
  final Formation formation;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l;
    final ar = app.isAr;
    final onPitch = team.lineup.contains(player.id);
    final slotIndex = team.lineup.indexOf(player.id);

    return Container(
      decoration: BoxDecoration(
        color: XI.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: onPitch ? XI.accent.withValues(alpha: 0.35) : XI.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PlayerEditorScreen(teamId: team.id, playerId: player.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
          child: Row(
            children: [
              PhotoAvatar(
                path: player.photoPath,
                size: 44,
                ring: 1.6,
                initials: player.name.trim().isEmpty ? null : player.name.trim().substring(0, 1),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 34,
                child: Text(
                  '${player.number}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: 'Anton', fontSize: 20, color: XI.ink),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      player.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'ElMessiri',
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      onPitch
                          ? '${l.onPitch} · ${formation.slots[slotIndex].role.short(ar)}'
                          : l.onBench,
                      style: TextStyle(
                        fontFamily: 'ElMessiri',
                        fontSize: 11.5,
                        color: onPitch ? XI.accent : XI.muted,
                      ),
                    ),
                  ],
                ),
              ),
              PosBadge(pos: player.pos, ar: ar, compact: true),
              PopupMenuButton<String>(
                color: XI.surface2,
                icon: const Icon(Icons.more_vert_rounded, color: XI.muted, size: 20),
                onSelected: (value) {
                  switch (value) {
                    case 'xi':
                      team.autoPlace(player.id);
                      app.touch(team);
                      break;
                    case 'bench':
                      final slot = team.lineup.indexOf(player.id);
                      if (slot >= 0) team.sendToBench(slot);
                      app.touch(team);
                      break;
                    case 'edit':
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PlayerEditorScreen(teamId: team.id, playerId: player.id),
                        ),
                      );
                      break;
                    case 'delete':
                      _confirmDelete(context, app, team, player);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'xi',
                    child: Text(l.putInXI, style: const TextStyle(fontFamily: 'ElMessiri')),
                  ),
                  PopupMenuItem(
                    value: 'bench',
                    child: Text(l.sendToBench, style: const TextStyle(fontFamily: 'ElMessiri')),
                  ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(l.editPlayer, style: const TextStyle(fontFamily: 'ElMessiri')),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      l.delete,
                      style: const TextStyle(fontFamily: 'ElMessiri', color: XI.danger),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppState app, Team team, Player player) {
    final l = app.l;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: XI.surface2,
        title: Text(l.deletePlayer, style: const TextStyle(fontFamily: 'ElMessiri')),
        content: Text(
          player.name,
          style: const TextStyle(fontFamily: 'ElMessiri', color: XI.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.cancel, style: const TextStyle(fontFamily: 'ElMessiri', color: XI.muted)),
          ),
          TextButton(
            onPressed: () {
              team.removePlayer(player.id);
              app.touch(team);
              Navigator.of(ctx).pop();
            },
            child: Text(l.delete, style: const TextStyle(fontFamily: 'ElMessiri', color: XI.danger)),
          ),
        ],
      ),
    );
  }
}

class _EmptySquad extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l;
    return Padding(
      padding: const EdgeInsets.only(top: 70),
      child: Column(
        children: [
          const Icon(Icons.groups_2_outlined, size: 46, color: XI.muted),
          const SizedBox(height: 14),
          Text(
            l.emptySquadHint,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'ElMessiri',
              fontSize: 14,
              height: 1.5,
              color: XI.muted,
            ),
          ),
        ],
      ),
    );
  }
}
