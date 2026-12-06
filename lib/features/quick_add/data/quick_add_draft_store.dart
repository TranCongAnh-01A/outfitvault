import 'dart:convert';
import 'dart:io';

/// Device-level metadata of Quick Add (spec 4.6 / 8): which `draftId`s were
/// already saved as a Product, and which Outfit was used last. Lives next to
/// `control/` — **outside** any dataset, so it is not backed up and a restore
/// does not carry it. Entries expire after [ttl].
///
/// Format: `{"version":1,"lastOutfitId":"..","drafts":{"<id>":{"productId":"..","at":<ms>}}}`.
class QuickAddDraftStore {
  QuickAddDraftStore(
    this.path, {
    DateTime Function()? clock,
    this.ttl = const Duration(days: 30),
  }) : _clock = clock ?? DateTime.now;

  final String path;
  final Duration ttl;
  final DateTime Function() _clock;

  int get _nowMs => _clock().toUtc().millisecondsSinceEpoch;

  /// Product saved for [draftId], or null when unknown or expired.
  Future<String?> productFor(String draftId) async {
    final d = (await _read()).drafts[draftId];
    return d?.productId;
  }

  Future<void> record(String draftId, String productId) async {
    final s = await _read();
    s.drafts[draftId] = _Draft(productId, _nowMs);
    await _write(s);
  }

  Future<String?> lastOutfitId() async => (await _read()).lastOutfitId;

  Future<void> setLastOutfitId(String? id) async {
    final s = await _read();
    s.lastOutfitId = id;
    await _write(s);
  }

  /// Corrupt or missing file reads as empty: losing this only risks one
  /// duplicate, never user data. Expired drafts are dropped on the way.
  Future<_State> _read() async {
    final state = _State();
    try {
      final file = File(path);
      if (!await file.exists()) return state;
      final json = jsonDecode(await file.readAsString());
      if (json is! Map<String, Object?>) return state;
      final last = json['lastOutfitId'];
      if (last is String) state.lastOutfitId = last;
      final drafts = json['drafts'];
      final limit = _nowMs - ttl.inMilliseconds;
      if (drafts is Map<String, Object?>) {
        for (final e in drafts.entries) {
          final v = e.value;
          if (v is! Map<String, Object?>) continue;
          final pid = v['productId'];
          final at = v['at'];
          if (pid is String && at is int && at >= limit) {
            state.drafts[e.key] = _Draft(pid, at);
          }
        }
      }
    } on Object {
      return _State();
    }
    return state;
  }

  Future<void> _write(_State s) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    final tmp = File('$path.tmp');
    await tmp.writeAsString(
      jsonEncode({
        'version': 1,
        'lastOutfitId': s.lastOutfitId,
        'drafts': {
          for (final e in s.drafts.entries)
            e.key: {'productId': e.value.productId, 'at': e.value.at},
        },
      }),
      flush: true,
    );
    await tmp.rename(path);
  }
}

class _Draft {
  _Draft(this.productId, this.at);
  final String productId;
  final int at;
}

class _State {
  String? lastOutfitId;
  final drafts = <String, _Draft>{};
}
