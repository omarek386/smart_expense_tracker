import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // Track simple notifications triggered to prevent duplicate notifications during a single session
  final Set<String> _triggeredAlerts = {};

  Future<void> init() async {
    if (_initialized || kIsWeb) return;

    try {
      tz.initializeTimeZones();

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notificationsPlugin.initialize(
        settings,
        onDidReceiveNotificationResponse: (NotificationResponse details) {
          // Handle clicking the notification if needed
        },
      );

      _initialized = true;

      // Schedule the daily reminder once initialized
      await scheduleDailyReminder();
    } catch (e) {
      debugPrint("Failed to initialize notifications: $e");
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb) {
      debugPrint("[Web Notification Mock] ID: $id, Title: $title, Body: $body");
      return;
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'smart_expense_tracker_alerts',
          'Expense & Budget Alerts',
          channelDescription:
              'Notifications regarding budget limits and expense logging',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _notificationsPlugin.show(
        id,
        title,
        body,
        details,
        payload: payload,
      );
    } catch (e) {
      debugPrint("Error showing notification: $e");
    }
  }

  /// Check budget usage and trigger notifications if they hit thresholds.
  /// Prevents spamming the user by only notifying once per category limit per day/session
  Future<void> checkAndNotifyBudget(
    String category,
    double spent,
    double budget, {
    String currencySymbol = '\$',
  }) async {
    if (budget <= 0) return;

    final double percent = (spent / budget) * 100.0;
    final String todayKey =
        "${category}_${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}";
    final String displayName = category == 'total_monthly' ? 'Monthly Budget' : category;

    if (percent >= 100.0) {
      final String alertKey = "${todayKey}_100";
      if (!_triggeredAlerts.contains(alertKey)) {
        _triggeredAlerts.add(alertKey);
        await showNotification(
          id: category.hashCode + 100,
          title: "Budget Exceeded! 🚨",
          body:
              "You have spent $currencySymbol${spent.toStringAsFixed(2)} of your $currencySymbol${budget.toStringAsFixed(2)} budget for $displayName ($percent% used).",
        );
      }
    } else if (percent >= 80.0) {
      final String alertKey = "${todayKey}_80";
      if (!_triggeredAlerts.contains(alertKey)) {
        _triggeredAlerts.add(alertKey);
        await showNotification(
          id: category.hashCode + 80,
          title: "Budget Warning ⚠️",
          body:
              "You have spent $currencySymbol${spent.toStringAsFixed(2)} of your $currencySymbol${budget.toStringAsFixed(2)} budget for $displayName ($percent% used).",
        );
      }
    }
  }

  /// Schedule daily reminder to log expenses at 8:00 PM
  Future<void> scheduleDailyReminder() async {
    if (kIsWeb) return;

    try {
      await _notificationsPlugin.zonedSchedule(
        999, // Reminder ID
        "Track Your Spending 💸",
        "Don't forget to record today's transactions to stay on top of your goals!",
        _nextInstanceOfEightPM(),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_reminders',
            'Daily Reminders',
            channelDescription:
                'Daily scheduled reminders to log daily transactions',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint("Error scheduling daily reminder: $e");
    }
  }

  tz.TZDateTime _nextInstanceOfEightPM() {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      20,
      0,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
