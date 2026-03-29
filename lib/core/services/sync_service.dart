import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SyncService {
  SyncService._();
  static final SyncService instance = SyncService._();

  static const _queueKey = 'pending_workouts';

  Timer? _retryTimer;

  // ── Init — retry every 30s ────────────────────────────
  void init() {
    _retryTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => forceSync(),
    );
    // Try on startup too
    forceSync();
  }

  void dispose() => _retryTimer?.cancel();

  // ── Step 1: Save locally only (instant, no network) ──
  Future<void> saveLocal(Map<String, dynamic> workout) async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getStringList(_queueKey) ?? [];
    raw.add(jsonEncode(workout));
    await prefs.setStringList(_queueKey, raw);
    debugPrint('[SyncService] 💾 Saved locally. Queue: ${raw.length}');
  }

  // ── Step 2: Upload all pending (called in background) ─
  Future<void> forceSync() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getStringList(_queueKey) ?? [];
    if (raw.isEmpty) return;

    debugPrint('[SyncService] ☁️ Uploading ${raw.length} workout(s)...');

    final remaining = <String>[];

    for (final item in raw) {
      try {
        final data = jsonDecode(item) as Map<String, dynamic>;

        // Convert ISO string back to Timestamp
        if (data['date'] is String) {
          data['date'] = Timestamp.fromDate(
            DateTime.parse(data['date'] as String),
          );
        }

        await FirebaseFirestore.instance
            .collection('users/$uid/workouts')
            .add(data)
            .timeout(const Duration(seconds: 10));

        debugPrint('[SyncService] ✅ Uploaded: ${data['type']}');
      } catch (e) {
        debugPrint('[SyncService] ❌ Failed (will retry): $e');
        remaining.add(item);
      }
    }

    await prefs.setStringList(_queueKey, remaining);
    debugPrint('[SyncService] Queue after sync: ${remaining.length}');
  }

  // ── Old method kept for compatibility ─────────────────
  Future<void> saveWorkout(Map<String, dynamic> workout) async {
    await saveLocal(workout);
    await forceSync();
  }

  Future<int> get pendingCount async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_queueKey) ?? []).length;
  }
}