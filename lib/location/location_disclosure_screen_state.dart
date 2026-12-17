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
    final brand = AppBrand.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final blocked = widget.tracker.access == LocationAccess.deniedForever;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrandHeader(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: brand.mark,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.location_on_outlined,
                    size: 26,
                    color: brand.onMark,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Location while you collect',
                  key: const Key('location.title'),
                  style: textTheme.headlineSmall?.copyWith(
                    color: brand.onHeader,
                    fontWeight: FontWeight.w800,
                    fontSize: 28,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Turn this on to record payments.',
                  style: textTheme.bodyLarge?.copyWith(
                    color: brand.onHeader,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pagePadding,
                24,
                AppTheme.pagePadding,
                16,
              ),
              children: [
                Text(
                  'What happens',
                  style: textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: [
                      _Point(
                        icon: Icons.schedule,
                        text: "Your location is recorded every 5 minutes while "
                            "you're signed in, and with each payment, even "
                            'when the app is closed.',
                      ),
                      _Point(
                        icon: Icons.account_balance_outlined,
                        text: 'Your branch sees it with your payments.',
                      ),
                      _Point(
                        icon: Icons.battery_std_outlined,
                        text: "Your phone's battery level goes with it.",
                      ),
                      _Point(
                        icon: Icons.stop_circle_outlined,
                        text: "It stops when you submit the day's collections "
                            'or sign out.',
                      ),
                      _Point(
                        icon: Icons.notifications_none,
                        text: 'A notification shows while it runs.',
                      ),
                    ],
                  ),
                ),
                if (blocked || _refused) ...[
                  const SizedBox(height: 16),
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
            minimum: const EdgeInsets.fromLTRB(
              AppTheme.pagePadding,
              0,
              AppTheme.pagePadding,
              20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PrimaryButton(
                  key: const Key('location.turnOn'),
                  onPressed: _turnOn,
                  child: Text(blocked ? 'Open settings' : 'Turn on location'),
                ),
                const SizedBox(height: 12),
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
    );
  }
}
