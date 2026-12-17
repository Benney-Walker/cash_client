import 'dart:async';

import 'package:flutter/material.dart';

import '../common/primary_button.dart';
import '../common/quiet_card.dart';
import '../common/screen_header.dart';
import '../outbox/outbox.dart';
import '../outbox/outbox_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';

part 'payment_saved_screen_state.dart';
part 'outbox_status_chip.dart';
part 'payment_saved_screen_detail_row.dart';

/// Shown once a payment is confirmed (design C1, owner decision
/// 2026-11-24): it's saved on the phone and held for 5 minutes. Laid out
/// as design B "receipt card" (owner 2026-12-14).
///
/// During those minutes Correct reopens the filled-in payment form; there's
/// no cancelling (owner decision 2026-11-24). Then the payment is sent once
/// there's a connection. The screen follows the payment in the outbox, so a
/// correction shows here at once, and once the server has it the chip says
/// so: success only after the backend confirms it.
class PaymentSavedScreen extends StatefulWidget {
  const PaymentSavedScreen({
    super.key,
    required this.payment,
    required this.outbox,
    required this.onCorrect,
    required this.onDone,
  });

  /// The payment as it was saved; the outbox holds its latest version.
  final OutboxPayment payment;
  final Outbox outbox;
  final void Function(OutboxPayment payment) onCorrect;
  final VoidCallback onDone;

  @override
  State<PaymentSavedScreen> createState() => _PaymentSavedScreenState();
}

/// A held payment's status: "Can correct · 4:12" inside its 5 minutes,
/// then "Sends when online".
String outboxStatusLabel(Duration left) => left > Duration.zero
    ? 'Can correct · ${formatCountdown(left)}'
    : 'Sends when online';

/// "4:58".
String formatCountdown(Duration duration) {
  final totalSeconds = duration.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
