import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage_service.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// TODAY STATS — bugungi statistikani cache qilib saqlaydi
// Timer tugaganda invalidate qilinadi
// ═══════════════════════════════════════════════════════════════════════════════

class TodayStats {
  final int pomodoroCount;
  final int focusMinutes;

  const TodayStats({
    this.pomodoroCount = 0,
    this.focusMinutes = 0,
  });
}

class TodayStatsNotifier extends StateNotifier<TodayStats> {
  TodayStatsNotifier() : super(const TodayStats()) {
    _load();
  }

  void _load() {
    state = TodayStats(
      pomodoroCount: StorageService.getTodayPomodoros(),
      focusMinutes: StorageService.getTodayMinutes(),
    );
  }

  void refresh() => _load();
}

final todayStatsProvider =
    StateNotifierProvider<TodayStatsNotifier, TodayStats>(
  (ref) => TodayStatsNotifier(),
);
