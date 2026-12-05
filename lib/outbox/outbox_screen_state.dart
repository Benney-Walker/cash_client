part of 'outbox_screen.dart';

class _OutboxScreenState extends State<OutboxScreen> {
  Timer? _ticker;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    widget.outbox.refresh();
    // The countdowns need a rebuild every second.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.outbox.waiting.isNotEmpty) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _tryAgain() async {
    if (_syncing) {
      return;
    }
    setState(() => _syncing = true);
    final report = await widget.onSync();
    if (!mounted) {
      return;
    }
    setState(() => _syncing = false);
    final refusedLeft = widget.outbox.refused.length;
    final String message;
    if (report.offline) {
      message = "Couldn't reach the server. The app tries again when "
          "you're online.";
    } else if (refusedLeft > 0) {
      message = report.sent > 0
          ? '${_payments(report.sent)} sent. ${_payments(refusedLeft)} still '
              'refused. Report it to your admin.'
          : 'Still refused. Report it to your admin.';
    } else if (report.sent > 0) {
      message = '${_payments(report.sent)} sent.';
    } else {
      message = 'Nothing is ready to send yet.';
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static String _payments(int n) => n == 1 ? '1 payment' : '$n payments';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListenableBuilder(
          listenable: widget.outbox,
          builder: (context, _) {
            final outbox = widget.outbox;
            final now = outbox.now();
            final refused = outbox.refused;
            final waiting = outbox.waiting;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                const _OutboxHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (outbox.isEmpty) const _EmptyOutbox(),
                      if (refused.isNotEmpty) ...[
                        _SectionLabel.refused(count: refused.length),
                        const SizedBox(height: 8),
                        for (final (i, p) in refused.indexed)
                          _RefusedRow(key: Key('outbox.refused.$i'), payment: p),
                        const SizedBox(height: 4),
                        OutlinedButton.icon(
                          key: const Key('outbox.tryAgain'),
                          onPressed: _tryAgain,
                          icon: _syncing
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    semanticsLabel: 'Sending',
                                  ),
                                )
                              : const Icon(Icons.refresh),
                          label: const Text('Try again now'),
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (waiting.isNotEmpty) ...[
                        _SectionLabel.waiting(count: waiting.length),
                        const SizedBox(height: 8),
                        for (final (i, p) in waiting.indexed)
                          _WaitingRow(
                            key: Key('outbox.waiting.$i'),
                            index: i,
                            payment: p,
                            now: now,
                            onCorrect: widget.onCorrect,
                          ),
                      ],
                      if (!outbox.isEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Payments are sent when their 5 minutes are up and '
                          "the phone is online, even when the app is closed. "
                          'Refused payments are tried again each time.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color:
                                  Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
