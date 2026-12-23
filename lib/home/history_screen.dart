import 'package:flutter/material.dart';

import '../collector/collector_api.dart';
import '../collector/collector_models.dart';
import '../common/brand_header.dart';
import '../common/money.dart';
import '../common/quiet_card.dart';
import '../theme/app_brand.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';
import 'payment_row.dart';
import 'today.dart';

part 'history_filter.dart';
part 'history_screen_state.dart';
part 'history_screen_day.dart';
part 'history_screen_history_header.dart';
part 'history_screen_payment_list.dart';
part 'history_screen_submission_card.dart';
part 'history_screen_load_error.dart';
part 'history_screen_empty_history.dart';

/// The collector's history, design Y1 with the day switcher Y-A (owner
/// decisions 2026-11-24), laid out as design A "day switcher in the header"
/// (owner 2026-12-14):
///
/// - The header band with round arrows to step between today and the 6
///   days before it (7 days in all), and that day's total and count.
/// - Type filters, then the day's payments as the server has them
///   (`GET /api/v1/collectors/me/payments?date=`), newest first, failed ones
///   with the server's reason. Payments still on the phone aren't here:
///   home and the Outbox show them (owner decision 2026-11-15, confirmed
///   2026-11-24).
/// - Under them, that day's submission, if there was one
///   (`GET /api/v1/collectors/me/submissions`): waiting or approved, and the
///   cash.
///
/// Days are downloaded when first shown and kept while the app is signed
/// in; pull down to download again. Nothing is saved on the phone, so
/// History is gone once the session ends.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.api,
    this.active = true,
    this.now = DateTime.now,
  });

  final CollectorApi api;

  /// Whether the History tab is showing. It downloads only then, and the
  /// shown day again each time the tab is opened.
  final bool active;

  /// Replaceable in tests.
  final DateTime Function() now;

  /// Today and the 6 days before it (owner decision 2026-11-24).
  static const daysShown = 7;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Today · Tue 24 Nov", "Yesterday · Mon 23 Nov" or "Sun 22 Nov".
String historyDayLabel(DateTime day, int daysBack) {
  final date =
      '${_weekdays[day.weekday - 1]} ${day.day} ${_months[day.month - 1]}';
  return switch (daysBack) {
    0 => 'Today · $date',
    1 => 'Yesterday · $date',
    _ => date,
  };
}

/// "16 payments", "1 payment" or "No payments".
String paymentCountLabel(int count) => switch (count) {
      0 => 'No payments',
      1 => '1 payment',
      _ => '$count payments',
    };
