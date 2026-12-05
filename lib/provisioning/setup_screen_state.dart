import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/shield_illustration.dart';
import '../common/glass_card.dart';
import '../common/gradient_button.dart';
import '../common/gradient_wash.dart';
import '../theme/app_gradients.dart';
import 'provisioning_failure.dart';
import 'setup_banner.dart';
import 'setup_code_formatter.dart';
import 'setup_screen.dart';

/// [SetupScreen]'s state: the code field and sending it.
class SetupScreenState extends State<SetupScreen> {
  static const _cardMaxWidth = 440.0;
  static const _spinnerSize = 22.0;
  static const _codeLetterSpacing = 2.0;
  static const _codeHint = 'XXXX-XXXX-XXXX';
  static const _warning =
      'This phone will only work with that credit union. Only Bynex Labs '
      'can change it.';

  final _codeController = TextEditingController();

  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      // On success the app moves on to the credit union's sign-in.
      await widget.controller.activate(_codeController.text);
    } on ProvisioningFailure catch (failure) {
      if (mounted) {
        setState(() => _error = failure.userMessage);
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gradients = AppGradients.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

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
                      const SizedBox(height: 24),
                      const ShieldIllustration(),
                      const SizedBox(height: 8),
                      Text(
                        'Set up this phone',
                        style: textTheme.titleLarge?.copyWith(
                          color: gradients.panelText,
                          fontWeight: FontWeight.w700,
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final note
                                    in widget.controller.keptPayments) ...[
                                  SetupBanner(
                                    key: Key('setup.kept.${note.creditUnionId}'),
                                    message: note.message,
                                    isError: false,
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                GlassCard(child: _buildCard(context)),
                              ],
                            ),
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
    final theme = Theme.of(context);
    final gradients = AppGradients.of(context);
    final textTheme = theme.textTheme;
    final startError = widget.controller.startError;
    final canSubmit = startError == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Everything on the glass uses the main panel colour; the secondary
        // tone is too faint on dark-mode glass.
        Text(
          'Setup code from your credit union',
          style: textTheme.titleMedium?.copyWith(
            color: gradients.panelText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('setup.code'),
          controller: _codeController,
          enabled: canSubmit && !_submitting,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: TextInputAction.done,
          inputFormatters: [SetupCodeFormatter()],
          style: textTheme.titleMedium?.copyWith(
            letterSpacing: _codeLetterSpacing,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          decoration: const InputDecoration(
            hintText: _codeHint,
            prefixIcon: Icon(Icons.key_outlined),
          ),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 12),
        Text(
          _warning,
          key: const Key('setup.warning'),
          style: textTheme.bodyMedium?.copyWith(color: gradients.panelText),
        ),
        if (startError != null) ...[
          const SizedBox(height: 16),
          SetupBanner(key: const Key('setup.startError'), message: startError),
        ] else if (_error != null) ...[
          const SizedBox(height: 16),
          SetupBanner(key: const Key('setup.error'), message: _error!),
        ],
        const SizedBox(height: 20),
        GradientButton(
          key: const Key('setup.submit'),
          // Stays enabled while sending so the spinner sits on the full
          // gradient; _submit ignores repeat taps instead.
          onPressed: canSubmit ? _submit : null,
          child: _submitting
              ? SizedBox.square(
                  dimension: _spinnerSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: gradients.onButton,
                    semanticsLabel: 'Setting up',
                  ),
                )
              : const Text('Set up'),
        ),
      ],
    );
  }
}
