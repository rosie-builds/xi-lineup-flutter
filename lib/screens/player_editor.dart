import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/jersey.dart';
import '../widgets/player_token.dart';

class PlayerEditorScreen extends StatefulWidget {
  const PlayerEditorScreen({
    super.key,
    required this.teamId,
    this.playerId,
    this.startInXI = false,
    this.slot,
  });

  final String teamId;
  final String? playerId;
  final bool startInXI;
  final int? slot;

  @override
  State<PlayerEditorScreen> createState() => _PlayerEditorScreenState();
}

class _PlayerEditorScreenState extends State<PlayerEditorScreen> {
  late final TextEditingController _name;
  late final TextEditingController _number;
  PlayerPos _pos = PlayerPos.mf;
  String? _photoPath;
  bool _busy = false;
  String? _error;

  Team? get _team => AppScope.read(context).teamById(widget.teamId);
  Player? get _player {
    final id = widget.playerId;
    if (id == null) return null;
    return _team?.playerById(id);
  }

  @override
  void initState() {
    super.initState();
    final p = widget.playerId;
    final app = AppScope.read(context);
    final team = app.teamById(widget.teamId);
    final existing = p == null ? null : team?.playerById(p);
    _name = TextEditingController(text: existing?.name ?? '');
    _number = TextEditingController(
      text: existing?.number.toString() ?? '${_nextFreeNumber(team)}',
    );
    _pos = existing?.pos ?? PlayerPos.mf;
    _photoPath = existing?.photoPath;
  }

  int _nextFreeNumber(Team? team) {
    if (team == null) return 1;
    final used = team.players.map((p) => p.number).toSet();
    for (var n = 1; n <= 99; n++) {
      if (!used.contains(n)) return n;
    }
    return 99;
  }

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l;
    final editing = _player != null;
    return Scaffold(
      backgroundColor: XI.bg,
      appBar: AppBar(
        title: Text(editing ? l.editPlayer : l.addPlayer),
        actions: [
          if (editing)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded, color: XI.danger),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
          children: [
            Center(child: _photoPicker(app, l)),
            const SizedBox(height: 22),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontFamily: 'ElMessiri', fontSize: 16),
              decoration: InputDecoration(labelText: l.playerName),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _number,
                    keyboardType: TextInputType.number,
                    maxLength: 2,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontFamily: 'Anton', fontSize: 18),
                    decoration: InputDecoration(
                      labelText: l.number,
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 3,
                  child: _ShirtPreview(number: _number.text, pos: _pos, kit: _team?.kit ?? Kit.presets[0]),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              l.position,
              style: const TextStyle(
                fontFamily: 'ElMessiri',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: XI.muted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in PlayerPos.values)
                  GestureDetector(
                    onTap: () => setState(() => _pos = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 130),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: _pos == p ? XI.accent : XI.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _pos == p ? XI.accent : XI.line),
                      ),
                      child: Text(
                        p.short(app.isAr),
                        style: TextStyle(
                          fontFamily: 'ElMessiri',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _pos == p ? const Color(0xFF04140B) : XI.ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(
                _error!,
                style: const TextStyle(fontFamily: 'ElMessiri', color: XI.danger, fontSize: 13),
              ),
            ],
            const SizedBox(height: 26),
            FilledButton(
              onPressed: _busy ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: XI.accent,
                foregroundColor: const Color(0xFF04140B),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                l.save,
                style: const TextStyle(
                  fontFamily: 'ElMessiri',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoPicker(AppState app, L l) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _pick(ImageSource.gallery),
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [XI.accent, XI.gold]),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 8)),
                  ],
                ),
                child: PhotoAvatar(path: _photoPath, size: 108, ring: 3, ringColor: XI.bg),
              ),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: const BoxDecoration(color: XI.accent, shape: BoxShape.circle),
                child: const Icon(Icons.photo_camera_rounded, size: 16, color: Color(0xFF04140B)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PhotoAction(
              icon: Icons.photo_library_outlined,
              label: l.fromGallery,
              onTap: () => _pick(ImageSource.gallery),
            ),
            const SizedBox(width: 10),
            _PhotoAction(
              icon: Icons.photo_camera_outlined,
              label: l.fromCamera,
              onTap: () => _pick(ImageSource.camera),
            ),
            if (_photoPath != null) ...[
              const SizedBox(width: 10),
              _PhotoAction(
                icon: Icons.close_rounded,
                label: l.removePhoto,
                onTap: () => setState(() => _photoPath = null),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 88,
        preferredCameraDevice: CameraDevice.front,
      );
      if (file == null) return;
      setState(() => _busy = true);
      final app = AppScope.read(context);
      final bytes = await file.readAsBytes();
      final ext = _extOf(file.name);
      final saved = await app.storePhoto(bytes, ext);
      if (!mounted) return;
      setState(() {
        _photoPath = saved ?? file.path;
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Photo: $e';
      });
    }
  }

  String _extOf(String name) {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return 'jpg';
    final ext = name.substring(dot + 1).toLowerCase();
    return (ext == 'png' || ext == 'webp' || ext == 'jpg' || ext == 'jpeg') ? ext : 'jpg';
  }

  Future<void> _save() async {
    final app = AppScope.read(context);
    final l = app.l;
    final team = app.teamById(widget.teamId);
    if (team == null) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l.nameRequired);
      return;
    }
    final number = int.tryParse(_number.text.trim()) ?? 0;
    if (number < 1 || number > 99) {
      setState(() => _error = l.number);
      return;
    }
    final clash = team.players.any((p) => p.number == number && p.id != widget.playerId);
    if (clash) {
      setState(() => _error = l.numberTaken);
      return;
    }

    final existing = _player;
    if (existing != null) {
      existing
        ..name = name
        ..number = number
        ..pos = _pos
        ..photoPath = _photoPath;
      app.touch(team);
    } else {
      final player = Player(
        id: app.newPlayerId(),
        name: name,
        number: number,
        pos: _pos,
        photoPath: _photoPath,
      );
      team.addPlayer(player);
      if (widget.startInXI && widget.slot != null) {
        team.placeInSlot(player.id, widget.slot!);
      }
      app.touch(team);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final app = AppScope.read(context);
    final l = app.l;
    final team = app.teamById(widget.teamId);
    final player = _player;
    if (team == null || player == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: XI.surface2,
        title: Text(l.deletePlayer, style: const TextStyle(fontFamily: 'ElMessiri')),
        content: Text(player.name, style: const TextStyle(fontFamily: 'ElMessiri', color: XI.muted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancel, style: const TextStyle(fontFamily: 'ElMessiri', color: XI.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.delete, style: const TextStyle(fontFamily: 'ElMessiri', color: XI.danger)),
          ),
        ],
      ),
    );
    if (ok == true) {
      team.removePlayer(player.id);
      app.touch(team);
      if (mounted) Navigator.of(context).pop();
    }
  }
}

class _ShirtPreview extends StatelessWidget {
  const _ShirtPreview({required this.number, required this.pos, required this.kit});

  final String number;
  final PlayerPos pos;
  final Kit kit;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Container(
      height: 92,
      decoration: BoxDecoration(
        color: XI.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: XI.line),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 62,
            height: 74,
            child: CustomPaint(
              painter: JerseyPainter(
                kit: kit,
                number: int.tryParse(number) ?? 0,
              ),
            ),
          ),
          const SizedBox(width: 10),
          PosBadge(pos: pos, ar: app.isAr),
        ],
      ),
    );
  }
}

class _PhotoAction extends StatelessWidget {
  const _PhotoAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: XI.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: XI.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: XI.muted),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontFamily: 'ElMessiri', fontSize: 12, color: XI.ink),
            ),
          ],
        ),
      ),
    );
  }
}
