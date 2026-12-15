import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../di/providers.dart';
import '../../domain/models/expense.dart';
import '../../domain/reminder_math.dart';
import '../../features/home/view_model/home_view_model.dart';

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return ReminderScheduler(ref);
});

class ReminderScheduler {
  ReminderScheduler(this._ref);

  final Ref _ref;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool? _permissionGranted;

  bool get supportsScheduling =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool? get permissionGranted => _permissionGranted;

  Future<void> initialize() async {
    if (_initialized || !supportsScheduling) return;

    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    if (!supportsScheduling) return false;
    await initialize();

    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      _permissionGranted = granted ?? false;
      return _permissionGranted!;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      _permissionGranted = granted ?? false;
      return _permissionGranted!;
    }

    _permissionGranted = true;
    return true;
  }

  Future<void> rescheduleAll({List<Expense>? expenses}) async {
    if (!supportsScheduling) return;
    await initialize();

    List<Expense> list;
    if (expenses != null) {
      list = expenses;
    } else {
      try {
        list = await _ref.read(expenseRepositoryProvider).list();
      } catch (_) {
        list = _ref.read(expensesModelProvider).valueOrNull ?? const [];
      }
    }

    await _plugin.cancelAll();

    final now = DateTime.now();
    for (final expense in list) {
      if (!expense.timeSensitive) continue;
      final notifyAt = notifyAtFor(expense, now);
      final due = nextDueDate(expense, now);
      if (notifyAt == null || due == null) continue;

      var scheduled = DateTime(
        notifyAt.year,
        notifyAt.month,
        notifyAt.day,
        9,
      );
      if (!scheduled.isAfter(now)) {
        final dueDay = DateTime(due.year, due.month, due.day);
        final today = DateTime(now.year, now.month, now.day);
        if (dueDay.isBefore(today)) continue;
        scheduled = now.add(const Duration(minutes: 1));
      }

      await _plugin.zonedSchedule(
        id: _notificationId(expense.id),
        title: expense.name,
        body: 'Due ${_formatDate(due)}',
        scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'payment_reminders',
            'Payment reminders',
            channelDescription: 'Upcoming time-sensitive payments',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  static int _notificationId(String expenseId) =>
      expenseId.hashCode & 0x7fffffff;

  static String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
