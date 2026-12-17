import 'package:flutter/material.dart';

import '../common/app_mark.dart';
import '../common/brand_header.dart';
import '../common/info_note.dart';
import '../common/primary_button.dart';
import '../theme/app_brand.dart';
import 'provisioning_failure.dart';
import 'setup_banner.dart';
import 'setup_code_formatter.dart';
import 'setup_screen.dart';

/// [SetupScreen]'s state: the code field and sending it.
class SetupScreenState extends State<SetupScreen> {
  static const _bodyMaxWidth = 480.0;
  static const _spinnerSize = 22.0;
  static const _codeLetterSpacing = 2.0;
  static const _codeHint = 'XXXX-XXXX-XXXX';
  static const _hint = 'Enter the setup code your credit union gave you.';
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
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BrandHeader(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const AppMark(),
                          const SizedBox(width: 12),
                          Text(
                            'Cash Client',
                            style: textTheme.titleMedium?.copyWith(
                              color: brand.onHeader,
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Set up this phone',
                        style: textTheme.headlineMedium?.copyWith(
                          color: brand.onHeader,
                          fontWeight: FontWeight.w800,
                          fontSize: 30,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _hint,
                        style: textTheme.bodyLarge?.copyWith(
                          color: brand.onHeader,
                          fontSize: 15,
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
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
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
    final textTheme = Theme.of(context).textTheme;
    final startError = widget.controller.startError;
    final canSubmit = startError == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final note in widget.controller.keptPayments) ...[
          SetupBanner(
            key: Key('setup.kept.${note.creditUnionId}'),
            message: note.message,
            isError: false,
          ),
          const SizedBox(height: 20),
        ],
        Text(
          'Setup code from your credit union',
          style: textTheme.labelLarge?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const Key('setup.code'),
          controller: _codeController,
          enabled: canSubmit && !_submitting,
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
          decoration: const InputDecoration(hintText: _codeHint),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 20),
        const InfoNote(
          key: Key('setup.warning'),
          icon: Icons.info_outline,
          message: _warning,
        ),
        if (startError != null) ...[
          const SizedBox(height: 16),
          SetupBanner(key: const Key('setup.startError'), message: startError),
        ] else if (_error != null) ...[
          const SizedBox(height: 16),
          SetupBanner(key: const Key('setup.error'), message: _error!),
        ],
        const Spacer(),
        const SizedBox(height: 20),
        PrimaryButton(
          key: const Key('setup.submit'),
          // Stays enabled while sending so the spinner sits on the full
          // colour; _submit ignores repeat taps instead.
          onPressed: canSubmit ? _submit : null,
          child: _submitting
              ? SizedBox.square(
                  dimension: _spinnerSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: scheme.onPrimary,
                    semanticsLabel: 'Setting up',
                  ),
                )
              : const Text('Set up'),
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
}
