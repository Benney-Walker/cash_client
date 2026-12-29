import 'dart:async';

import 'package:flutter/material.dart';

import '../common/brand_header.dart';
import '../common/names.dart';
import '../common/primary_button.dart';
import '../common/quiet_card.dart';
import '../theme/app_brand.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';
import 'payment_row.dart';
import 'today.dart';

export 'payment_row.dart' show clockTime;

part 'home_screen_home_header.dart';
part 'home_screen_today_card.dart';
part 'home_screen_maybe_refresh.dart';
part 'home_screen_recent_list.dart';
part 'home_screen_recent_list_state.dart';
part 'home_screen_outbox_row.dart';
part 'home_screen_location_off.dart';
part 'home_screen_action_tiles.dart';
part 'home_screen_tile_content.dart';
part 'home_screen_figure_tile.dart';
part 'home_screen_empty_recent.dart';

/// The collector's home, design B "today card and action tiles" (owner
/// 2026-12-14): the greeting and name in the yellow/black header; a grey
/// card with today's total, savings and shares; two square action tiles;
/// then the Outbox row and the recent payments.
///
/// When payments are waiting on the phone or were refused, the Outbox row
/// sits under the action tiles and opens the Outbox.
///
/// Record deposit opens the payment flow and Submit today's collections the
/// Submit today screen.
///
/// Today's figures and the 5 latest payments come from [today] (design T1,
/// owner decisions 2026-11-24): the server's day summary plus the payments
/// still on the phone. Pulling down refreshes them.
///
/// While location is off or not allowed, the Record deposit tile becomes
/// "Turn on location to record" (design H-B): payments need a location point (D34,
/// owner decision 2026-11-24).
///
/// There's no Withdrawal button: collector withdrawal requests were removed
/// (owner decision 2026-11-15). Members withdraw at a branch office.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.staffName,
    required this.onSeeAll,
    required this.onRecordDeposit,
    required this.onSubmitDay,
    this.roleName,
    this.submitsDay = true,
    this.outboxWaiting = 0,
    this.outboxRefused = 0,
    this.onOpenOutbox,
    this.locationOff = false,
    this.onTurnOnLocation,
    this.today = TodayView.empty,
    this.onRefresh,
    this.now = DateTime.now,
  });

  /// As the backend returns it, which is upper case.
  final String staffName;

  /// "Manager" or "Agent", shown as a badge by the name; null for a
  /// collector.
  final String? roleName;

  /// Collectors submit their day; managers and agents don't (banking PR
  /// #44): for them the second tile is the Outbox (Ben, option B, 29 Dec
  /// 2026) and the Outbox row goes.
  final bool submitsDay;

  /// Opens the full history.
  final VoidCallback onSeeAll;

  /// Opens the record-payment flow (savings deposit or share purchase).
  final VoidCallback onRecordDeposit;
  final VoidCallback onSubmitDay;

  /// Payments on the phone the backend doesn't have yet. The Outbox row
  /// only shows when there's at least one.
  final int outboxWaiting;
  final int outboxRefused;
  final VoidCallback? onOpenOutbox;

  /// Location is off or not allowed, so payments can't be recorded.
  final bool locationOff;
  final VoidCallback? onTurnOnLocation;

  /// Today's figures and recent payments.
  final TodayView today;

  /// Pull to refresh; null turns it off.
  final Future<void> Function()? onRefresh;

  /// For the greeting; replaceable in tests.
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: _MaybeRefresh(
        onRefresh: onRefresh,
        child: ListView(
          // So pull-to-refresh works even when the page doesn't scroll.
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            _HomeHeader(
              greeting: greetingFor(now()),
              name: staffName,
              roleName: roleName,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pagePadding,
                18,
                AppTheme.pagePadding,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TodayCard(today: today),
                  const SizedBox(height: 14),
                  _ActionTiles(
                    locationOff: locationOff,
                    onRecordDeposit: onRecordDeposit,
                    onTurnOnLocation: onTurnOnLocation,
                    onSubmitDay: onSubmitDay,
                    submitsDay: submitsDay,
                    outboxCount: outboxWaiting + outboxRefused,
                    outboxRefused: outboxRefused,
                    onOpenOutbox: onOpenOutbox,
                  ),
                  if (locationOff) ...[
                    const SizedBox(height: 8),
                    const _LocationOff(),
                  ],
                  if (submitsDay && outboxWaiting + outboxRefused > 0) ...[
                    const SizedBox(height: 14),
                    _OutboxRow(
                      waiting: outboxWaiting,
                      refused: outboxRefused,
                      onTap: onOpenOutbox,
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Recent',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        key: const Key('home.seeAll'),
                        onPressed: onSeeAll,
                        child: const Text('See all'),
                      ),
                    ],
                  ),
                  if (today.recent.isEmpty)
                    const _EmptyRecent()
                  else
                    _RecentList(
                      payments: today.recent,
                      onOpenOutbox: onOpenOutbox,
                      now: now,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Good morning", "Good afternoon" or "Good evening" for the phone's time.
String greetingFor(DateTime time) {
  if (time.hour < 12) {
    return 'Good morning';
  }
  if (time.hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}

/// "14 payments · 2 on this phone", or "No records yet today".
String todayCountLabel(TodayView today) {
  if (today.count == 0) {
    return 'No records yet today';
  }
  final payments = today.count == 1 ? '1 payment' : '${today.count} payments';
  return today.onPhone == 0
      ? payments
      : '$payments · ${today.onPhone} on this phone';
}

/// Shown only when the server's figures couldn't be downloaded: when they
/// date from, or that only the phone's payments are counted.
String? todayUpdatedLabel(TodayView today) {
  final why = switch (today.problem) {
    TodayProblem.none => null,
    TodayProblem.offline => 'offline',
    TodayProblem.failed => "couldn't update",
  };
  if (why == null) {
    return null;
  }
  final at = today.updatedAt;
  if (at == null) {
    return 'Only payments on this phone · $why';
  }
  return 'Updated ${clockTime(at)} · $why';
}
