import 'models.dart' show PlayerPos;

class Slot {
  const Slot(this.x, this.y, this.role);

  /// 0 = left touchline, 1 = right touchline.
  final double x;

  /// 0 = opponent goal line (top), 1 = own goal line (bottom).
  final double y;

  final PlayerPos role;
}

class Formation {
  const Formation(this.key, this.label, this.slots);

  final String key;
  final String label;
  final List<Slot> slots;
}

const List<Formation> kFormations = [
  Formation('433', '4-3-3', [
    Slot(0.50, 0.868, PlayerPos.gk),
    Slot(0.15, 0.735, PlayerPos.df),
    Slot(0.365, 0.775, PlayerPos.df),
    Slot(0.635, 0.775, PlayerPos.df),
    Slot(0.85, 0.735, PlayerPos.df),
    Slot(0.28, 0.555, PlayerPos.mf),
    Slot(0.50, 0.610, PlayerPos.mf),
    Slot(0.72, 0.555, PlayerPos.mf),
    Slot(0.17, 0.280, PlayerPos.fw),
    Slot(0.50, 0.215, PlayerPos.fw),
    Slot(0.83, 0.280, PlayerPos.fw),
  ]),
  Formation('442', '4-4-2', [
    Slot(0.50, 0.868, PlayerPos.gk),
    Slot(0.14, 0.740, PlayerPos.df),
    Slot(0.37, 0.780, PlayerPos.df),
    Slot(0.63, 0.780, PlayerPos.df),
    Slot(0.86, 0.740, PlayerPos.df),
    Slot(0.13, 0.500, PlayerPos.mf),
    Slot(0.37, 0.550, PlayerPos.mf),
    Slot(0.63, 0.550, PlayerPos.mf),
    Slot(0.87, 0.500, PlayerPos.mf),
    Slot(0.36, 0.245, PlayerPos.fw),
    Slot(0.64, 0.245, PlayerPos.fw),
  ]),
  Formation('4231', '4-2-3-1', [
    Slot(0.50, 0.868, PlayerPos.gk),
    Slot(0.14, 0.740, PlayerPos.df),
    Slot(0.37, 0.780, PlayerPos.df),
    Slot(0.63, 0.780, PlayerPos.df),
    Slot(0.86, 0.740, PlayerPos.df),
    Slot(0.36, 0.600, PlayerPos.mf),
    Slot(0.64, 0.600, PlayerPos.mf),
    Slot(0.16, 0.420, PlayerPos.mf),
    Slot(0.50, 0.380, PlayerPos.mf),
    Slot(0.84, 0.420, PlayerPos.mf),
    Slot(0.50, 0.185, PlayerPos.fw),
  ]),
  Formation('352', '3-5-2', [
    Slot(0.50, 0.868, PlayerPos.gk),
    Slot(0.25, 0.780, PlayerPos.df),
    Slot(0.50, 0.805, PlayerPos.df),
    Slot(0.75, 0.780, PlayerPos.df),
    Slot(0.09, 0.520, PlayerPos.mf),
    Slot(0.32, 0.590, PlayerPos.mf),
    Slot(0.50, 0.500, PlayerPos.mf),
    Slot(0.68, 0.590, PlayerPos.mf),
    Slot(0.91, 0.520, PlayerPos.mf),
    Slot(0.36, 0.235, PlayerPos.fw),
    Slot(0.64, 0.235, PlayerPos.fw),
  ]),
  Formation('532', '5-3-2', [
    Slot(0.50, 0.868, PlayerPos.gk),
    Slot(0.08, 0.660, PlayerPos.df),
    Slot(0.29, 0.765, PlayerPos.df),
    Slot(0.50, 0.795, PlayerPos.df),
    Slot(0.71, 0.765, PlayerPos.df),
    Slot(0.92, 0.660, PlayerPos.df),
    Slot(0.29, 0.510, PlayerPos.mf),
    Slot(0.50, 0.460, PlayerPos.mf),
    Slot(0.71, 0.510, PlayerPos.mf),
    Slot(0.36, 0.235, PlayerPos.fw),
    Slot(0.64, 0.235, PlayerPos.fw),
  ]),
  Formation('343', '3-4-3', [
    Slot(0.50, 0.868, PlayerPos.gk),
    Slot(0.25, 0.780, PlayerPos.df),
    Slot(0.50, 0.805, PlayerPos.df),
    Slot(0.75, 0.780, PlayerPos.df),
    Slot(0.11, 0.545, PlayerPos.mf),
    Slot(0.38, 0.590, PlayerPos.mf),
    Slot(0.62, 0.590, PlayerPos.mf),
    Slot(0.89, 0.545, PlayerPos.mf),
    Slot(0.19, 0.265, PlayerPos.fw),
    Slot(0.50, 0.200, PlayerPos.fw),
    Slot(0.81, 0.265, PlayerPos.fw),
  ]),
  Formation('4141', '4-1-4-1', [
    Slot(0.50, 0.868, PlayerPos.gk),
    Slot(0.14, 0.740, PlayerPos.df),
    Slot(0.37, 0.780, PlayerPos.df),
    Slot(0.63, 0.780, PlayerPos.df),
    Slot(0.86, 0.740, PlayerPos.df),
    Slot(0.50, 0.630, PlayerPos.mf),
    Slot(0.13, 0.460, PlayerPos.mf),
    Slot(0.37, 0.500, PlayerPos.mf),
    Slot(0.63, 0.500, PlayerPos.mf),
    Slot(0.87, 0.460, PlayerPos.mf),
    Slot(0.50, 0.205, PlayerPos.fw),
  ]),
  Formation('451', '4-5-1', [
    Slot(0.50, 0.868, PlayerPos.gk),
    Slot(0.14, 0.740, PlayerPos.df),
    Slot(0.37, 0.780, PlayerPos.df),
    Slot(0.63, 0.780, PlayerPos.df),
    Slot(0.86, 0.740, PlayerPos.df),
    Slot(0.08, 0.505, PlayerPos.mf),
    Slot(0.30, 0.565, PlayerPos.mf),
    Slot(0.50, 0.520, PlayerPos.mf),
    Slot(0.70, 0.565, PlayerPos.mf),
    Slot(0.92, 0.505, PlayerPos.mf),
    Slot(0.50, 0.205, PlayerPos.fw),
  ]),
  Formation('4411', '4-4-1-1', [
    Slot(0.50, 0.868, PlayerPos.gk),
    Slot(0.14, 0.740, PlayerPos.df),
    Slot(0.37, 0.780, PlayerPos.df),
    Slot(0.63, 0.780, PlayerPos.df),
    Slot(0.86, 0.740, PlayerPos.df),
    Slot(0.13, 0.520, PlayerPos.mf),
    Slot(0.37, 0.575, PlayerPos.mf),
    Slot(0.63, 0.575, PlayerPos.mf),
    Slot(0.87, 0.520, PlayerPos.mf),
    Slot(0.50, 0.350, PlayerPos.mf),
    Slot(0.50, 0.180, PlayerPos.fw),
  ]),
];

Formation formationFor(String key) {
  for (final f in kFormations) {
    if (f.key == key) return f;
  }
  return kFormations.first;
}

List<Slot> formationSlots(String key) => formationFor(key).slots;

/// Rebuilds the lineup for a new formation while keeping the same eleven.
///
/// First pass keeps every player in a slot of his own position, in the order
/// he was already in; second pass fills the remaining slots with whoever is
/// left, so nobody is dropped when the shape changes.
List<String?> remapLineup({
  required List<Slot> oldSlots,
  required List<String?> oldLineup,
  required List<Slot> newSlots,
  required PlayerPos Function(String playerId) posOf,
}) {
  final out = List<String?>.filled(newSlots.length, null);
  final used = <String>{};

  for (var i = 0; i < newSlots.length; i++) {
    for (var j = 0; j < oldLineup.length; j++) {
      final id = oldLineup[j];
      if (id == null || used.contains(id)) continue;
      if (posOf(id) == newSlots[i].role) {
        out[i] = id;
        used.add(id);
        break;
      }
    }
  }

  final leftovers = <String>[
    for (final id in oldLineup)
      if (id != null && !used.contains(id)) id,
  ];
  var k = 0;
  for (var i = 0; i < out.length; i++) {
    if (out[i] == null && k < leftovers.length) {
      out[i] = leftovers[k++];
    }
  }
  return out;
}
