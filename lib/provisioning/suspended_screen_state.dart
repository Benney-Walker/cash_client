import 'package:flutter/material.dart';

import '../common/app_mark.dart';
import '../common/brand_header.dart';
import '../common/primary_button.dart';
import '../theme/app_brand.dart';
import '../theme/app_status_colors.dart';
import 'setup_banner.dart';
import 'suspended_screen.dart';

/// [SuspendedScreen]'s state: Try again and what it found.
class SuspendedScreenState extends State<SuspendedScreen> {
  static const _bodyMaxWidth = 480.0;
  static const _spinnerSize = 22.0;
  static const _iconSize = 36.0;
  static const _iconCircleSize = 72.0;
  static const _headline =
      "This credit union's access is suspended.";
  static const _explanation =
      'Contact Bynex Labs. You can sign in again once access is back.';
  static const _stillSuspended = 'Access is still suspended.';
  static const _unreachable =
      "Can't reach Bynex Labs. Check your connection and try again.";

  bool _checking = false;
  String? _result;

  Future<void> _tryAgain() async {
    if (_checking) {
      return;
    }
    setState(() {
      _checking = true;
      _result = null;
    });
    final reached = await widget.controller.tryAgain();
    // When access is back the app moves on to sign-in and this screen goes.
    if (mounted) {
      setState(() {
        _checking = false;
        _result = reached ? _stillSuspended : _unreachable;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    final name = widget.controller.config?.creditUnionName ?? '';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BrandHeader(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Row(
                    children: [
                      const AppMark(size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cash Client',
                              style: textTheme.titleMedium?.copyWith(
                                color: brand.onHeader,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (name.isNotEmpty)
                              Text(
                                name,
                                key: const Key('suspended.creditUnion'),
                                style: textTheme.bodySmall?.copyWith(
                                  color: brand.onHeaderSubtle,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: _bodyMaxWidth),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 48, 24, 20),
                        child: _buildBody(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = AppStatusColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final waiting = widget.controller.waitingPayments;
    final result = _result;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: _iconCircleSize,
            height: _iconCircleSize,
            decoration: BoxDecoration(
              color: status.dangerContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.block, size: _iconSize, color: status.danger),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          _headline,
          key: const Key('suspended.headline'),
          textAlign: TextAlign.center,
          style: textTheme.titleLarge?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w800,
            fontSize: 22,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          _explanation,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            fontSize: 15,
            height: 1.5,
          ),
        ),
        if (waiting > 0) ...[
          const SizedBox(height: 24),
          SetupBanner(
            key: const Key('suspended.waiting'),
            message: waitingPaymentsMessage(waiting),
            isError: false,
          ),
        ],
        if (result != null) ...[
          const SizedBox(height: 16),
          Text(
            result,
            key: const Key('suspended.result'),
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: status.danger,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const Spacer(),
        const SizedBox(height: 20),
        PrimaryButton(
          key: const Key('suspended.tryAgain'),
          onPressed: _tryAgain,
          child: _checking
              ? SizedBox.square(
                  dimension: _spinnerSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: scheme.onPrimary,
                    semanticsLabel: 'Checking',
                  ),
                )
              : const Text('Try again'),
        ),
        const SizedBox(height: 12),
        Text(
          'Version ${widget.appInfo.versionLabel} · Powered by Bynex Labs',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  /// "3 payments are waiting on this phone. They're sent once access is
  /// back."
  static String waitingPaymentsMessage(int count) {
    final payments = count == 1 ? '1 payment is' : '$count payments are';
    return "$payments waiting on this phone. They're sent once access is "
        'back.';
  }
}
