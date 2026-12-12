import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets/poster.dart';

class PosterScreen extends StatefulWidget {
  const PosterScreen({super.key, required this.teamId});

  final String teamId;

  @override
  State<PosterScreen> createState() => _PosterScreenState();
}

class _PosterScreenState extends State<PosterScreen> {
  final GlobalKey _posterKey = GlobalKey();
  bool _sharing = false;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final team = app.teamById(widget.teamId);
    if (team == null) return const Scaffold(backgroundColor: XI.bg);
    final l = app.l;

    return Scaffold(
      backgroundColor: XI.bg,
      appBar: AppBar(title: Text(l.poster)),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: RepaintBoundary(
                      key: _posterKey,
                      child: MatchdayPoster(team: team, ar: app.isAr),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _sharing ? null : () => _share(team.name),
                      icon: _sharing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.ios_share_rounded, size: 19),
                      label: Text(
                        l.share,
                        style: const TextStyle(
                          fontFamily: 'ElMessiri',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: XI.accent,
                        foregroundColor: const Color(0xFF04140B),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.ar
                        ? 'هتطلع صورة 1080×1350 جاهزة للنشر'
                        : 'Exports a 1080×1350 image, ready to post',
                    style: const TextStyle(fontFamily: 'ElMessiri', fontSize: 11.5, color: XI.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _share(String teamName) async {
    final app = AppScope.read(context);
    final l = app.l;
    setState(() => _sharing = true);
    try {
      final boundary = _posterKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('poster not ready');
      final image = await boundary.toImage(pixelRatio: 1.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('encode failed');
      final bytes = data.buffer.asUint8List();

      if (kIsWeb) {
        await Share.share('${l.shareText} · $teamName');
        return;
      }
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/xi_poster_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles([XFile(file.path)], text: '${l.shareText} · $teamName');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l.exportFailed}: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}
