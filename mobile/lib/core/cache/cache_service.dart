import 'package:get_storage/get_storage.dart';

class _CacheEntry {
  final dynamic data;
  final DateTime expiresAt;
  _CacheEntry(this.data, this.expiresAt);
  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Two-layer TTL cache:
///   Layer 1 — in-memory (fast, lost on app restart)
///   Layer 2 — disk via GetStorage (survives restarts, 24 h default TTL)
///
/// Key convention:
///   'rooms'              — room list
///   'user_stats'         — pendingCount / settledCount
///   'room_detail_<id>'   — room + expenses + settlements bundle
///   'analytics_<id>'     — raw expenses + room for analytics
///   'balances_<id>'      — balances + settlements
///   'activity'           — aggregated activity feed
class CacheService {
  CacheService._();
  static final instance = CacheService._();

  final _store = <String, _CacheEntry>{};
  final _disk  = GetStorage();

  // ── In-memory ────────────────────────────────────────────────────────────────

  T? get<T>(String key) {
    final entry = _store[key];
    if (entry == null || entry.isExpired) {
      _store.remove(key);
      return null;
    }
    return entry.data as T?;
  }

  void set(
    String key,
    dynamic data, {
    Duration ttl = const Duration(minutes: 3),
  }) {
    _store[key] = _CacheEntry(data, DateTime.now().add(ttl));
  }

  // ── Disk ─────────────────────────────────────────────────────────────────────

  /// Persists [serializable] (must be JSON-compatible) to disk under [key].
  /// Default TTL is 24 hours so data survives app restarts.
  void setToDisk(
    String key,
    dynamic serializable, {
    Duration ttl = const Duration(hours: 24),
  }) {
    _disk.write('cache_$key', {
      'data': serializable,
      'expiresAt': DateTime.now().add(ttl).toIso8601String(),
    });
  }

  /// Reads from disk, parses via [parse], and returns the result.
  /// Returns null if the key is missing or its disk TTL has expired.
  T? getFromDisk<T>(String key, T Function(dynamic) parse) {
    final raw = _disk.read<Map>('cache_$key');
    if (raw == null) return null;
    final expiresAt = DateTime.tryParse(raw['expiresAt'] as String? ?? '');
    if (expiresAt == null || DateTime.now().isAfter(expiresAt)) {
      _disk.remove('cache_$key');
      return null;
    }
    try {
      return parse(raw['data']);
    } catch (_) {
      _disk.remove('cache_$key');
      return null;
    }
  }

  // ── Invalidation ─────────────────────────────────────────────────────────────

  void invalidate(String key) {
    _store.remove(key);
    _disk.remove('cache_$key');
  }

  /// Removes all in-memory keys that start with [prefix].
  /// Useful for invalidating all room-scoped keys: invalidatePrefix('room_detail_').
  void invalidatePrefix(String prefix) =>
      _store.removeWhere((k, _) => k.startsWith(prefix));
}
