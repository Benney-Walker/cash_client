import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/initials_avatar.dart';
import '../common/money.dart';
import '../common/primary_button.dart';
import '../common/screen_header.dart';
import '../theme/app_brand.dart';
import '../theme/app_theme.dart';
import 'collector_models.dart';

part 'payment_draft.dart';
part 'record_payment_screen_state.dart';
part 'record_payment_screen_type_card.dart';
part 'record_payment_screen_member_line.dart';

/// Step 2 of recording a payment (design P1): the type, amount and an
/// optional note for the chosen member. Laid out as design B "big amount"
/// (owner 2026-12-14): the member in the header, the two accounts as cards
/// and the amount large in the middle.
///
/// The same form corrects a payment during its 5 minutes on the phone
/// (design C1, owner decision 2026-11-24): filled in with [initialType]
/// and [initialAmount], titled "Correct payment", without the note, which
/// a correction doesn't change.
class RecordPaymentScreen extends StatefulWidget {
  const RecordPaymentScreen({
    super.key,
    required this.member,
    required this.onContinue,
    this.title = 'Record payment',
    this.actionLabel = 'Continue',
    this.showNote = true,
    this.initialType,
    this.initialAmount,
    this.banner,
  });

  final CollectorMember member;
  final void Function(BuildContext context, PaymentDraft draft) onContinue;
  final String title;
  final String actionLabel;
  final bool showNote;
  final PaymentType? initialType;
  final Cedis? initialAmount;

  /// Shown under the amount, such as the time left to correct.
  final Widget? banner;

  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}
