part of 'login_screen.dart';

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _staffIdController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _submitting = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _staffIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      await widget.sessions.signIn(
        // Staff IDs never contain spaces, so trailing ones from the keyboard
        // are dropped. The password is sent exactly as typed.
        staffId: _staffIdController.text.trim(),
        password: _passwordController.text,
      );
      // Normally the app has already moved past this screen by now.
      if (mounted) {
        setState(() => _submitting = false);
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _error = signInErrorMessage(error);
      });
      // A failed attempt shouldn't leave the password sitting in the field.
      _passwordController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    final creditUnion = widget.appInfo.creditUnionName;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BrandHeader(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const AppMark(),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cash Client',
                                style: textTheme.titleMedium?.copyWith(
                                  color: brand.onHeader,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                              ),
                              Text(
                                'Daily collections',
                                style: textTheme.bodySmall?.copyWith(
                                  color: brand.onHeaderSubtle,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Text(
                        'Sign in',
                        style: textTheme.headlineMedium?.copyWith(
                          color: brand.onHeader,
                          fontWeight: FontWeight.w800,
                          fontSize: 30,
                        ),
                      ),
                      if (creditUnion.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        // The credit union from the signed config.
                        Text(
                          creditUnion,
                          key: const Key('login.creditUnion'),
                          style: textTheme.bodyLarge?.copyWith(
                            color: brand.onHeader,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      // Keeps the form a comfortable width on tablets.
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                        child: _buildForm(context),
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

  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final labelStyle = textTheme.labelLarge?.copyWith(
      color: scheme.onSurface,
      fontWeight: FontWeight.w600,
    );
    final secondary = textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w500,
    );

    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Use the staff ID and password the office gave you.',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            Text('Staff ID', style: labelStyle),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('login.staffId'),
              controller: _staffIdController,
              enabled: !_submitting,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: const [AutofillHints.username],
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter your staff ID'
                  : null,
            ),
            const SizedBox(height: 18),
            Text('Password', style: labelStyle),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('login.password'),
              controller: _passwordController,
              enabled: !_submitting,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                suffixIcon: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      textStyle: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    child: Text(
                      _obscurePassword ? 'Show' : 'Hide',
                      semanticsLabel:
                          _obscurePassword ? 'Show password' : 'Hide password',
                    ),
                  ),
                ),
              ),
              textInputAction: TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _submit(),
              validator: (value) =>
                  (value == null || value.isEmpty) ? 'Enter your password' : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              _Banner.error(message: _error!),
            ] else if (widget.sessions.sessionEndedByServer) ...[
              const SizedBox(height: 16),
              const _Banner.notice(
                message: 'Your session has ended. Sign in again to continue. '
                    "If today's collections were approved, you can sign in "
                    'again tomorrow.',
              ),
            ],
            const Spacer(),
            const SizedBox(height: 20),
            PrimaryButton(
              key: const Key('login.submit'),
              // Stays enabled while signing in so the spinner sits on the
              // full colour; _submit ignores repeat taps instead.
              onPressed: _submit,
              child: _submitting
                  ? SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: scheme.onPrimary,
                        semanticsLabel: 'Signing in',
                      ),
                    )
                  : const Text('Sign in'),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline, size: 14, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Text('Collectors only', style: secondary),
                Text(' · ', style: secondary),
                Text('Protected', style: secondary),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Version ${widget.appInfo.versionLabel} · Powered by Bynex Labs',
              key: const Key('login.version'),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
