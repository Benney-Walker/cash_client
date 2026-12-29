import 'dart:async';

import 'package:flutter/material.dart';

import '../outbox/outbox.dart';
import '../outbox/outbox_store.dart';
import '../theme/app_brand.dart';
import '../theme/app_theme.dart';
import 'collector_models.dart';
import 'member_directory.dart';
import 'payment_saved_screen.dart';
import 'record_payment_screen.dart';

part 'correct_payment_screen_state.dart';

/// Opens the correction for a payment still in its minute (design C1,
/// owner decision 2026-11-24): the Record payment form, filled in, where
/// the collector can change the amount or move it to the member's other
/// account. The note stays as it was, and the minute doesn't restart.
///
/// The member's accounts come from the branch list saved on the phone; if
/// the member isn't in it any more, only the amount can change.
Future<void> openCorrection(
  BuildContext context, {
  required OutboxPayment payment,
  required Outbox outbox,
  required MemberDirectory directory,
}) async {
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final member = await _memberFor(payment, directory);
  if (!payment.isCorrectable(outbox.now())) {
    messenger.showSnackBar(const SnackBar(content: Text(_tooLate)));
    return;
  }
  await navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => _CorrectPaymentScreen(
        payment: payment,
        member: member,
        outbox: outbox,
        onDone: (message) {
          navigator.pop();
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        },
      ),
    ),
  );
}

const _tooLate = "The time to correct it is up, so this payment can't be changed. "
    "It's sent as it was.";

Future<CollectorMember> _memberFor(
  OutboxPayment payment,
  MemberDirectory directory,
) async {
  final saved = await directory.saved();
  for (final member in saved?.members ?? const <CollectorMember>[]) {
    if (member.accounts.any((a) => a.accountNumber == payment.accountNumber)) {
      return member;
    }
  }
  return CollectorMember(
    name: payment.memberName,
    accounts: [
      MemberAccount(accountNumber: payment.accountNumber, type: payment.type),
    ],
  );
}

class _CorrectPaymentScreen extends StatefulWidget {
  const _CorrectPaymentScreen({
    required this.payment,
    required this.member,
    required this.outbox,
    required this.onDone,
  });

  final OutboxPayment payment;
  final CollectorMember member;
  final Outbox outbox;
  final void Function(String message) onDone;

  @override
  State<_CorrectPaymentScreen> createState() => _CorrectPaymentScreenState();
}
