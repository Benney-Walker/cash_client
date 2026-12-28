import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../common/member_header_line.dart';
import '../common/primary_button.dart';
import '../common/quiet_card.dart';
import '../common/screen_header.dart';
import '../location/location_tracker.dart';
import '../outbox/outbox_store.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';
import 'idempotency.dart';
import 'record_payment_screen.dart';

part 'confirm_payment_screen_state.dart';
part 'confirm_payment_screen_error_banner.dart';

/// The check before the payment is kept: member, account and amount.
/// Design B "details card" (owner 2026-12-14): the member in the header,
/// the details on a grey card, Record payment and Edit right under it.
///
/// Paying into the wrong account is the costliest mistake a collector can
/// make, so the payment is only recorded from here. It's saved on the phone
/// and held for 5 minutes, when it can still be corrected, then sent (owner
/// decision 2026-11-23); the backend's answer, including any refusal, comes
/// then, through the Outbox. Recording also takes the payment's location
/// point, which can take up to 20 seconds; without a location the payment
/// isn't saved and the reason shows here.
class ConfirmPaymentScreen extends StatefulWidget {
  const ConfirmPaymentScreen({
    super.key,
    required this.draft,
    required this.save,
    required this.onSaved,
  });

  final PaymentDraft draft;

  /// Keeps the payment in the outbox under this screen's idempotency key.
  final Future<OutboxPayment> Function(PaymentDraft draft, String key) save;
  final void Function(BuildContext context, OutboxPayment payment) onSaved;

  @override
  State<ConfirmPaymentScreen> createState() => _ConfirmPaymentScreenState();
}
