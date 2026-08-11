import '../../../core/database/app_database.dart';
import 'notification_budget.dart';
import 'notification_models.dart';
import 'notification_preferences.dart';
import 'notification_scheduler.dart';

/// Central notification engine — candidates in, budgeted schedule out (PRD Ch.21.19).
class NotificationEngine {
  NotificationEngine(this._db, this._scheduler);

  final AppDatabase _db;
  final NotificationScheduler _scheduler;

  NotificationPreferences _preferences = const NotificationPreferences();
  var _ready = false;

  NotificationPreferences get preferences => _preferences;
  NotificationScheduler get scheduler => _scheduler;

  Future<void> initialize({NotificationTapCallback? onTap}) async {
    await _scheduler.initialize(onTap: onTap);
    _preferences = await NotificationPreferences.load();
    _ready = true;
  }

  Future<bool> requestPermissionAndReschedule() async {
    final granted = await _scheduler.requestPermission();
    if (granted) {
      await reschedule();
    }
    return granted;
  }

  Future<void> updatePreferences(NotificationPreferences next) async {
    _preferences = next;
    await next.save();
    await reschedule();
  }

  Future<List<NotificationCandidate>> previewSchedule({DateTime? now}) async {
    final clock = now ?? DateTime.now();
    final brief = await _db.getBriefForDate(clock);
    final candidates = buildDefaultCandidates(
      preferences: _preferences,
      now: clock,
      missionPreview: brief?.missionText,
    );
    return selectDailyNotifications(
      candidates: candidates,
      preferences: _preferences,
      now: clock,
    );
  }

  Future<void> reschedule({DateTime? now}) async {
    if (!_ready) return;
    if (!_preferences.enabled) {
      await _scheduler.cancelAll();
      return;
    }

    final selected = await previewSchedule(now: now);
    await _scheduler.scheduleCandidates(selected);
  }
}
