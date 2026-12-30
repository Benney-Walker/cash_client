import 'dart:async';

import 'package:flutter/material.dart';

import '../collector/collector_api.dart';
import '../collector/collector_models.dart';
import '../common/money.dart';
import '../common/primary_button.dart';
import '../common/screen_header.dart';
import '../outbox/outbox.dart';
import '../outbox/outbox_screen.dart';
import '../sync/payment_sync.dart';
import '../theme/app_brand.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';
import 'day_closure.dart';

part 'submit_day_screen_state.dart';
part 'submit_day_screen_header.dart';
part 'submit_day_screen_today_card.dart';
part 'submit_day_screen_waiting_card.dart';
part 'submit_day_screen_waiting_details.dart';
part 'submit_day_screen_amount_row.dart';
part 'submit_day_screen_count_row.dart';
part 'submit_day_screen_check.dart';
part 'submit_day_screen_check_kind.dart';
part 'submit_day_screen_error_banner.dart';
part 'submit_day_screen_load_error.dart';

/// Closing the day, design D1 ("Submit screen", owner decision 2026-11-16),
/// against backend PR #14 (decision D35).
///
/// Before submitting it shows today's totals and the payments still on the
/// phone. Submitting first sends every one of those, even those still in
/// their 5 minutes (backend, 23 Nov 2026), and goes ahead only once the
/// server has them all. Refused payments block it until the admin sorts
/// them out (owner decision 2026-11-16). After submitting, the same screen
/// shows the submission waiting for approval. Approval signs the collector
/// out; the screen checks every 30 seconds so the app notices.
class SubmitDayScreen extends StatefulWidget {
  const SubmitDayScreen({
    super.key,
    required this.api,
    required this.outbox,
    required this.dayClosure,
    required this.syncOutbox,
    required this.sendAllNow,
    this.pollEvery = const Duration(seconds: 30),
    this.now = DateTime.now,
  });

  final CollectorApi api;
  final Outbox outbox;
  final DayClosure dayClosure;

  /// Sends anything in the outbox that's ready, before the totals load.
  /// Also behind Try again in the Outbox opened from here.
  final Future<SyncReport> Function() syncOutbox;

  /// Sends every payment on the phone, held ones included, before
  /// submitting.
  final Future<SyncReport> Function() sendAllNow;
  final Duration pollEvery;

  /// The clock that says which day "today" is.
  final DateTime Function() now;

  @override
  State<SubmitDayScreen> createState() => _SubmitDayScreenState();
}
