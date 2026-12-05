import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/glass_card.dart';
import '../common/gradient_button.dart';
import '../common/gradient_wash.dart';
import '../theme/app_gradients.dart';
import 'setup_banner.dart';
import 'suspended_chip.dart';
import 'suspended_screen.dart';

/// [SuspendedScreen]'s state: Try again and what it found.
class SuspendedScreenState extends State<SuspendedScreen> {
  static const _cardMaxWidth = 440.0;
  static const _spinnerSize = 22.0;
  static const _iconSize = 44.0;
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
    final theme = Theme.of(context);
    final gradients = AppGradients.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final name = widget.controller.config?.creditUnionName ?? '';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: GradientWash(
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    children: [
                      const SizedBox(height: 32),
                      Icon(
                        Icons.lock_clock_outlined,
                        size: _iconSize,
                        color: gradients.panelText,
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          name,
                          key: const Key('suspended.creditUnion'),
                          textAlign: TextAlign.center,
                          style: textTheme.titleLarge?.copyWith(
                            color: gradients.panelText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        'Cash Client',
                        style: textTheme.bodyMedium?.copyWith(
                          color: gradients.panelTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: ConstrainedBox(
                          constraints:
                              const BoxConstraints(maxWidth: _cardMaxWidth),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: GlassCard(child: _buildCard(context)),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Version ${widget.appInfo.versionLabel} · '
                            'Powered by Bynex Labs',
                            style: textTheme.bodySmall?.copyWith(
                              color: gradients.panelTextSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context) {
    final gradients = AppGradients.of(context);
    final textTheme = Theme.of(context).textTheme;
    final waiting = widget.controller.waitingPayments;
    final result = _result;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SuspendedChip(),
        const SizedBox(height: 10),
        Text(
          _headline,
          key: const Key('suspended.headline'),
          style: textTheme.titleMedium?.copyWith(
            color: gradients.panelText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _explanation,
          style: textTheme.bodyMedium?.copyWith(color: gradients.panelText),
        ),
        if (waiting > 0) ...[
          const SizedBox(height: 12),
          SetupBanner(
            key: const Key('suspended.waiting'),
            message: waitingPaymentsMessage(waiting),
            isError: false,
          ),
        ],
        if (result != null) ...[
          const SizedBox(height: 12),
          Text(
            result,
            key: const Key('suspended.result'),
            style: textTheme.bodyMedium?.copyWith(color: gradients.panelText),
          ),
        ],
        const SizedBox(height: 20),
        GradientButton(
          key: const Key('suspended.tryAgain'),
          onPressed: _tryAgain,
          child: _checking
              ? SizedBox.square(
                  dimension: _spinnerSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: gradients.onButton,
                    semanticsLabel: 'Checking',
                  ),
                )
              : const Text('Try again'),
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
