import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/lineup_pitch.dart';
import 'lineup_screen.dart';

class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l;
    return Scaffold(
      backgroundColor: XI.bg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Header()),
            if (app.teams.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                sliver: SliverList.separated(
                  itemCount: app.teams.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => TeamCard(team: app.teams[i]),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final team = app.createTeam();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => LineupScreen(teamId: team.id)),
          );
        },
        backgroundColor: XI.accent,
        foregroundColor: const Color(0xFF04140B),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          l.newTeam,
          style: const TextStyle(
            fontFamily: 'ElMessiri',
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: XI.accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: XI.accent.withValues(alpha: 0.4)),
                      ),
                      child: const Text(
                        'XI',
                        style: TextStyle(
                          fontFamily: 'Anton',
                          fontSize: 18,
                          letterSpacing: 1,
                          color: XI.accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      l.appTitle,
                      style: const TextStyle(
                        fontFamily: 'ElMessiri',
                        fontSize: 26,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        color: XI.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l.tagline,
                  style: const TextStyle(
                    fontFamily: 'ElMessiri',
                    fontSize: 13.5,
                    color: XI.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _LangButton(),
        ],
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return TextButton(
      onPressed: app.toggleLang,
      style: TextButton.styleFrom(
        foregroundColor: XI.ink,
        backgroundColor: XI.surface,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: XI.line),
        ),
      ),
      child: Text(
        app.isAr ? 'EN' : 'ع',
        style: const TextStyle(
          fontFamily: 'ElMessiri',
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 120),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 210,
            height: 250,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 24, offset: const Offset(0, 12)),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: const _EmptyPitch(),
          ),
          const SizedBox(height: 26),
          Text(
            l.noTeams,
            style: const TextStyle(
              fontFamily: 'ElMessiri',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: XI.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.noTeamsHint,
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

class _EmptyPitch extends StatelessWidget {
  const _EmptyPitch();

  @override
  Widget build(BuildContext context) {
    final team = Team(
      id: 'preview',
      name: '',
      formation: '433',
      players: const [],
      lineup: List<String?>.filled(11, null),
      bench: const [],
      kit: Kit.presets[0],
    );
    return StaticPitch(team: team, tokenSize: 34, aspect: 1.19);
  }
}

class TeamCard extends StatelessWidget {
  const TeamCard({super.key, required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l;
    final formation = formationFor(team.formation);
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => LineupScreen(teamId: team.id)),
        );
      },
      onLongPress: () => _confirmDelete(context),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [XI.surface2, XI.surface],
          ),
          border: Border.all(color: XI.line),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 96,
                height: 118,
                child: StaticPitch(team: team, tokenSize: 20, aspect: 1.23, corner: 0, showNames: false),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    team.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'ElMessiri',
                      fontSize: 19,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: XI.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _Pill(text: formation.label, color: XI.gold),
                      const SizedBox(width: 6),
                      _Pill(
                        text: '${team.filledCount}/11',
                        color: team.filledCount == 11 ? XI.accent : XI.muted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${l.playerCount(team.players.length)} · ${team.benchCount} ${l.bench}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'ElMessiri',
                      fontSize: 12.5,
                      color: XI.muted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _confirmDelete(context),
              icon: const Icon(Icons.more_vert_rounded, color: XI.muted),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: XI.surface2,
        title: Text(l.deleteTeam, style: const TextStyle(fontFamily: 'ElMessiri')),
        content: Text(l.deleteTeamBody, style: const TextStyle(fontFamily: 'ElMessiri', color: XI.muted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.cancel, style: const TextStyle(fontFamily: 'ElMessiri', color: XI.muted)),
          ),
          TextButton(
            onPressed: () {
              app.deleteTeam(team.id);
              Navigator.of(ctx).pop();
            },
            child: Text(l.delete, style: const TextStyle(fontFamily: 'ElMessiri', color: XI.danger)),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'ElMessiri',
          fontSize: 11.5,
          height: 1.3,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
