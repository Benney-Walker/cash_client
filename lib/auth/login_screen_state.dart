part of 'login_screen.dart';

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _staffIdController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _submitting = false;
  bool _obscurePassword = true;

  /// The header's message (Ben, 29 Dec 2026), kept after [_messageShown]
  /// turns false so it can slide out.
  String? _message;
  bool _messageIsError = false;
  bool _messageShown = false;
  Timer? _messageTimer;

  /// How long a normal message stays: a sign-in error, the backend's
  /// answer, a Forgot password? note.
  static const _messageLifetime = Duration(seconds: 6);

  /// The session-ended notice stays longer: it tells a collector whose day
  /// was approved that they can't sign in again until tomorrow.
  static const _sessionEndedLifetime = Duration(minutes: 2);

  static const _sessionEndedMessage =
      'Your session has ended. Sign in again to continue. '
      "If today's collections were approved, you can sign in again tomorrow.";

  static const _noResetSiteMessage =
      "Your credit union hasn't set up password reset yet. Ask your office "
      'to reset your password.';
  static const _browserFailedMessage =
      "Couldn't open the password reset website. Check that a web browser "
      'is installed and try again.';

  @override
  void initState() {
    super.initState();
    if (widget.sessions.sessionEndedByServer) {
      _message = _sessionEndedMessage;
      _messageShown = true;
      _messageTimer = Timer(_sessionEndedLifetime, _hideMessage);
    }
  }

  void _showMessage(
    String message, {
    required bool isError,
    Duration lifetime = _messageLifetime,
  }) {
    _messageTimer?.cancel();
    setState(() {
      _message = message;
      _messageIsError = isError;
      _messageShown = true;
    });
    _messageTimer = Timer(lifetime, _hideMessage);
  }

  void _hideMessage() {
    _messageTimer?.cancel();
    _messageTimer = null;
    if (!mounted || !_messageShown) {
      return;
    }
    setState(() => _messageShown = false);
    // Gone for good once it has slid out.
    _messageTimer = Timer(_LoginHeader.slide, () {
      if (mounted && !_messageShown) {
        setState(() => _message = null);
      }
    });
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _staffIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    _hideMessage();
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
      setState(() => _submitting = false);
      _showMessage(signInErrorMessage(error), isError: true);
      // A failed attempt shouldn't leave the password sitting in the field.
      _passwordController.clear();
    }
  }

  /// Opens the credit union's reset website with the typed staff ID
  /// (design A, Ben 28 Dec 2026), or says why it can't.
  Future<void> _openPasswordReset() async {
    final link = widget.appInfo.passwordResetLink(
      staffId: _staffIdController.text,
    );
    if (link == null) {
      _showMessage(_noResetSiteMessage, isError: false);
      return;
    }
    _hideMessage();
    var opened = false;
    try {
      opened = await widget.openLink(link);
    } on Exception catch (error) {
      debugPrint('Reset website not opened: $error');
    }
    if (!opened && mounted) {
      _showMessage(_browserFailedMessage, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _LoginHeader(
                  creditUnion: widget.appInfo.creditUnionName,
                  message: _message,
                  messageIsError: _messageIsError,
                  messageShown: _messageShown,
                  onCloseMessage: _hideMessage,
                ),
                Expanded(
                  child: Padding(
                    padding: AppTheme.formBodyPadding(
                      context,
                      top: 28,
                      bottom: 20,
                    ),
                    child: _buildForm(context),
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const Key('login.forgotPassword'),
                onPressed: _submitting ? null : _openPasswordReset,
                child: const Text('Forgot password?'),
              ),
            ),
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
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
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
