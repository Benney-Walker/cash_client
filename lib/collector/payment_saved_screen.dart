import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/gradient_wash.dart';
import '../outbox/outbox.dart';
import '../outbox/outbox_store.dart';
import '../theme/app_gradients.dart';
import '../theme/app_status_colors.dart';

part 'payment_saved_screen_state.dart';
part 'outbox_status_chip.dart';

/// Shown once a payment is confirmed (design C1, owner decision
/// 2026-11-24): it's saved on the phone and held for 5 minutes.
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
