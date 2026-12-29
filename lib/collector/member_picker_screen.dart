import 'package:flutter/material.dart';

import '../common/initials_avatar.dart';
import '../common/screen_header.dart';
import '../theme/app_brand.dart';
import '../theme/app_theme.dart';
import 'collector_api.dart';
import 'collector_models.dart';
import 'member_cache.dart';
import 'member_directory.dart';

part 'member_picker_screen_state.dart';
part 'member_picker_screen_saved_footer.dart';
part 'member_picker_screen_stale_banner.dart';
part 'member_picker_screen_message.dart';
part 'member_picker_screen_member_row.dart';
part 'member_picker_screen_account_chip.dart';
part 'member_picker_screen_branch_chip.dart';
part 'member_picker_screen_branch_sheet.dart';

/// Step 1 of recording a payment (design P1): choose the member. Laid out
/// as design B "search in the header" (owner 2026-12-14).
///
/// Shows the list saved on the phone straight away and downloads a fresh
/// one in the background. Without a connection the saved list still works.
class MemberPickerScreen extends StatefulWidget {
  const MemberPickerScreen({
    super.key,
    required this.directory,
    required this.onMemberChosen,
    this.canChooseBranch = false,
  });

  final MemberDirectory directory;

  /// A manager may record for any branch's members (banking PR #44): the
  /// branch chip under the search chooses which (design A, Ben, 29 Dec
  /// 2026). Collectors and agents keep to their own branch.
  final bool canChooseBranch;
  final void Function(BuildContext context, CollectorMember member)
      onMemberChosen;

  @override
  State<MemberPickerScreen> createState() => _MemberPickerScreenState();
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "08:12" today, otherwise "14 Nov, 08:12".
String describeSavedAt(DateTime savedAt, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final time = '${savedAt.hour.toString().padLeft(2, '0')}:'
      '${savedAt.minute.toString().padLeft(2, '0')}';
  final sameDay = savedAt.year == today.year &&
      savedAt.month == today.month &&
      savedAt.day == today.day;
  return sameDay ? time : '${savedAt.day} ${_months[savedAt.month - 1]}, $time';
}
