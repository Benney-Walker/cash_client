part of 'location_disclosure_screen.dart';

class _LocationDisclosureScreenState extends State<LocationDisclosureScreen> {
  bool _asking = false;

  /// Set after the collector says no to Android's prompt.
  bool _refused = false;

  Future<void> _turnOn() async {
    if (_asking) {
      return;
    }
    final tracker = widget.tracker;
    setState(() => _asking = true);
    if (tracker.access == LocationAccess.deniedForever) {
      // Android won't ask again; only Settings can change it. Coming back
      // to the app re-checks.
      await tracker.fixAccess();
    } else {
      final access = await tracker.requestAccess();
      _refused = access == LocationAccess.denied ||
          access == LocationAccess.deniedForever;
    }
    if (mounted) {
      setState(() => _asking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final gradients = AppGradients.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final blocked = widget.tracker.access == LocationAccess.deniedForever;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WashHeader(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 40,
                      color: gradients.panelText,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Location while you collect',
                      key: const Key('location.title'),
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        color: gradients.panelText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                children: [
                  const _Point(
                    icon: Icons.schedule,
                    text: "Your location is recorded every 5 minutes while "
                        "you're signed in, and with each payment, even when "
                        'the app is closed.',
                  ),
                  const _Point(
                    icon: Icons.apartment_outlined,
                    text: 'Your branch sees it with your payments.',
                  ),
                  const _Point(
                    icon: Icons.battery_std_outlined,
                    text: "Your phone's battery level goes with it.",
                  ),
                  const _Point(
                    icon: Icons.stop_circle_outlined,
                    text: "It stops when you submit the day's collections or "
                        'sign out.',
                  ),
                  const _Point(
                    icon: Icons.notifications_none,
                    text: 'A notification shows while it runs.',
                  ),
                  if (blocked || _refused) ...[
                    const SizedBox(height: 8),
                    _Notice(
                      text: blocked
                          ? 'Location is blocked for this app. Open Settings, '
                              'tap Permissions, then Location, and choose '
                              'Allow only while using the app.'
                          : "Location wasn't allowed. Payments can't be "
                              'recorded without it.',
                    ),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GradientButton(
                    key: const Key('location.turnOn'),
                    onPressed: _turnOn,
                    child: Text(blocked ? 'Open settings' : 'Turn on location'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    key: const Key('location.signOut'),
                    onPressed: _asking ? null : widget.onSignOut,
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
