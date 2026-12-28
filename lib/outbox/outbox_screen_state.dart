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
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: ListenableBuilder(
        listenable: widget.outbox,
        builder: (context, _) {
          final outbox = widget.outbox;
          final now = outbox.now();
          final refused = outbox.refused;
          final waiting = outbox.waiting;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenHeader(
                title: 'Outbox',
                titleKey: const Key('outbox.title'),
                subtitle: "Payments the server doesn't have yet",
                below: outbox.isEmpty
                    ? null
                    : Row(
                        children: [
                          Expanded(
                            child: _CountTile(
                              key: const Key('outbox.waitingCount'),
                              count: waiting.length,
                              label: 'On this phone',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _CountTile(
                              key: const Key('outbox.refusedCount'),
                              count: refused.length,
                              label: 'Refused',
                              danger: refused.isNotEmpty,
                            ),
                          ),
                        ],
                      ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppTheme.pagePadding,
                    16,
                    AppTheme.pagePadding,
                    // Without the button bar, end above the phone's bar.
                    16 +
                        (outbox.isEmpty
                            ? MediaQuery.paddingOf(context).bottom
                            : 0),
                  ),
                  children: [
                    if (outbox.isEmpty) const _EmptyOutbox(),
                    for (final (i, p) in refused.indexed) ...[
                      _RefusedRow(key: Key('outbox.refused.$i'), payment: p),
                      const SizedBox(height: 10),
                    ],
                    for (final (i, p) in waiting.indexed) ...[
                      _WaitingRow(
                        key: Key('outbox.waiting.$i'),
                        index: i,
                        payment: p,
                        now: now,
                        onCorrect: widget.onCorrect,
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
              if (!outbox.isEmpty)
                SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(
                    AppTheme.pagePadding,
                    0,
                    AppTheme.pagePadding,
                    16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Payments are sent when their 5 minutes are up and '
                        "the phone is online, even when the app is closed. "
                        'Refused payments are tried again each time.',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      // Try again belongs to refused payments: waiting ones
                      // go by themselves.
                      if (refused.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        PrimaryButton(
                          key: const Key('outbox.tryAgain'),
                          onPressed: _tryAgain,
                          child: _syncing
                              ? SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: scheme.onPrimary,
                                    semanticsLabel: 'Sending',
                                  ),
                                )
                              : const Text('Try again now'),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
