import 'dart:async';

import 'package:flutter/material.dart';

import '../collector/payment_saved_screen.dart';
import '../common/primary_button.dart';
import '../common/screen_header.dart';
import '../sync/payment_sync.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';
import 'outbox.dart';
import 'outbox_store.dart';

part 'outbox_screen_state.dart';
part 'outbox_screen_count_tile.dart';
part 'outbox_screen_payment_line.dart';
part 'outbox_screen_refused_row.dart';
part 'outbox_screen_waiting_row.dart';
part 'outbox_screen_empty_outbox.dart';

/// Payments that haven't reached the backend yet, design R2 ("Outbox
/// screen", owner decision 2026-11-15), laid out as design B "count tiles
/// and cards" (owner 2026-12-14): counts in the header, refused payments
/// first as red cards with the backend's reason, then waiting ones as grey
/// cards with their countdown.
///
/// Refused payments are retried on every sync automatically; Try again
/// runs a sync now. They can't be changed or removed here (owner decision
/// 2026-11-15): the admin sorts out the cause. A payment still in its 5
/// minutes has Correct (design C1, owner decision 2026-11-24).
class OutboxScreen extends StatefulWidget {
  const OutboxScreen({
    super.key,
    required this.outbox,
    required this.onSync,
    this.onCorrect,
  });

  final Outbox outbox;
  final Future<SyncReport> Function() onSync;

  /// Opens the correction for a payment in its 5 minutes.
  final void Function(OutboxPayment payment)? onCorrect;

  @override
  State<OutboxScreen> createState() => _OutboxScreenState();
}

/// "09:42" in the phone's time zone.
String clockTime(DateTime time) {
  final t = time.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.hour)}:${two(t.minute)}';
}
