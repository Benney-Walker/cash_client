import 'package:flutter/material.dart';

import '../common/brand_header.dart';
import '../common/primary_button.dart';
import '../theme/app_brand.dart';
import '../theme/app_colors.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';
import 'location_platform.dart';
import 'location_tracker.dart';

part 'location_disclosure_screen_state.dart';
part 'location_disclosure_screen_point.dart';
part 'location_disclosure_screen_notice.dart';

/// Design L1, restyled as B ("card with yellow tiles", owner 2026-12-14):
/// shown after sign-in while location isn't allowed, before
/// Android's own prompt. It says what's recorded, who sees it and when it
/// stops (Google Play asks for this before an app tracks location in the
/// background), then asks.
///
/// Payments can't be recorded without location (owner decision
/// 2026-11-24), so the way past this screen is allowing it; the other way
/// out is signing out.
class LocationDisclosureScreen extends StatefulWidget {
  const LocationDisclosureScreen({
    super.key,
    required this.tracker,
    required this.onSignOut,
  });

  final LocationTracker tracker;
  final VoidCallback onSignOut;

  @override
  State<LocationDisclosureScreen> createState() =>
      _LocationDisclosureScreenState();
}
