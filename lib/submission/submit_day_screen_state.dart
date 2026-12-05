part of 'submit_day_screen.dart';

class _SubmitDayScreenState extends State<SubmitDayScreen> {
  CollectorDaySummary? _summary;
  DaySubmission? _submission;
  bool _loading = true;
  String? _loadError;
  bool _submitting = false;
  String? _submitError;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    // Already true on the first load, which starts from initState.
    if (!_loading || _loadError != null) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      await widget.syncOutbox();
    } catch (_) {
      // The checks below show whatever is still on the phone.
    }
    try {
      final results = await Future.wait<Object?>([
        widget.api.fetchLatestSubmission(),
        widget.api.fetchDaySummary(),
      ]);
      if (!mounted) {
        return;
      }
      final latest = results[0] as DaySubmission?;
      widget.dayClosure.update(latest);
      setState(() {
        _submission = latest != null && latest.isWaiting ? latest : null;
        _summary = results[1] as CollectorDaySummary;
        _loading = false;
      });
      _pollWhileWaiting();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _loadError = collectorErrorMessage(
          error,
          networkMessage: "Couldn't reach the server. Submitting needs a "
              'connection. Check it and try again.',
        );
      });
    }
  }

  /// While waiting, ask now and then: once it's approved the backend ends
  /// the session, the request gets a 401 and the app returns to sign-in.
  void _pollWhileWaiting() {
    _poll?.cancel();
    if (_submission == null) {
      return;
    }
    _poll = Timer.periodic(widget.pollEvery, (_) async {
      try {
        final latest = await widget.api.fetchLatestSubmission();
        if (!mounted) {
          return;
        }
        widget.dayClosure.update(latest);
        if (latest == null || !latest.isWaiting) {
          // Approved before the session ended here; reload the totals.
          _poll?.cancel();
          await _load();
        }
      } catch (_) {
        // Offline for now, or the session ended (handled by the app).
      }
    });
  }

  /// Why Submit can't go ahead yet, or null.
  String? _blocker() {
    final refused = widget.outbox.refused.length;
    if (refused > 0) {
      return '${_payments(refused)} on this phone ${refused == 1 ? 'was' : 'were'} '
          'refused by the server. Call your admin to sort '
          '${refused == 1 ? 'it' : 'them'} out before you submit.';
    }
    return null;
  }

  /// The total of the payments still on the phone (not refused), which
  /// Submit sends first.
  Cedis _heldTotal() => Cedis.pesewas(widget.outbox.waiting
      .fold<int>(0, (sum, p) => sum + p.amount.pesewas));

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    final blocker = _blocker();
    if (blocker != null) {
      setState(() => _submitError = blocker);
      return;
    }
    final held = widget.outbox.waiting.length;
    final total = Cedis.pesewas(
        (_summary?.total ?? Cedis.zero).pesewas + _heldTotal().pesewas);
    final heldNote = held == 0
        ? ''
        : '${_payments(held)} still on this phone '
            '${held == 1 ? 'is' : 'are'} sent first, so '
            '${held == 1 ? 'it' : 'they'} can\'t be corrected after this. ';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('submit.confirmDialog'),
        title: const Text("Submit today's collections?"),
        content: Text(
          "You'll hand in ${total.format()} to the office. $heldNote"
          "No more payments can be recorded until it's approved, and "
          'approval signs you out until tomorrow.',
        ),
        actions: [
          TextButton(
            key: const Key('submit.cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('submit.confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _submitting = true;
      _submitError = null;
    });
    // Everything on the phone goes first: the backend counts only what it
    // has, and refuses payments created before the submission.
    final report = await widget.sendAllNow();
    if (!mounted) {
      return;
    }
    // Payments refused while being sent now block it, as before.
    final refusedNow = _blocker();
    final stillHeld = widget.outbox.waiting.length;
    if (refusedNow != null || stillHeld > 0) {
      setState(() {
        _submitting = false;
        _submitError = refusedNow ??
            "Couldn't send ${_payments(stillHeld)} still on this phone"
                '${report.offline ? '' : ' to the server'}. Check your '
                'connection and tap Submit collections again.';
      });
      return;
    }
    try {
      final submission = await widget.api.submitDay();
      if (!mounted) {
        return;
      }
      widget.dayClosure.update(submission);
      setState(() {
        _submitting = false;
        _submission = submission.isWaiting ? submission : null;
      });
      _pollWhileWaiting();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        // The backend's own words, such as when the collector can submit.
        _submitError = collectorErrorMessage(
          error,
          networkMessage: "Couldn't reach the server. Check your connection "
              "and tap Submit collections again. It won't be submitted twice.",
        );
      });
    }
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
          builder: (context, _) => RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: EdgeInsets.zero,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _Header(
                  child: _loading && _summary == null && _submission == null
                      ? null
                      : _submission != null
                          ? _WaitingCard(submission: _submission!)
                          : _summary != null
                              ? _TodayCard(summary: _summary!)
                              : null,
                ),
                if (_loading) const LinearProgressIndicator(minHeight: 2),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: _body(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final submission = _submission;
    if (submission != null) {
      return _WaitingDetails(submission: submission);
    }

    final summary = _summary;
    if (summary == null) {
      if (_loadError == null) {
        return const SizedBox.shrink();
      }
      return _LoadError(message: _loadError!, onRetry: _load);
    }

    final outbox = widget.outbox;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _AmountRow(label: 'Savings', amount: summary.savingsTotal),
                const SizedBox(height: 6),
                _AmountRow(label: 'Shares', amount: summary.sharesTotal),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _outboxCheck(outbox),
              ],
            ),
          ),
        ),
        if (_submitError != null) ...[
          const SizedBox(height: 12),
          _ErrorBanner(message: _submitError!),
        ],
        const SizedBox(height: 16),
        GradientButton(
          key: const Key('submit.button'),
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: 'Submitting',
                  ),
                )
              : const Text('Submit collections'),
        ),
      ],
    );
  }

  Widget _outboxCheck(Outbox outbox) {
    final refused = outbox.refused.length;
    final waiting = outbox.waiting.length;
    if (refused > 0) {
      return _Check.blocked(
        key: const Key('submit.outboxCheck'),
        text: '${_payments(refused)} refused · call your admin',
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => OutboxScreen(
            outbox: outbox,
            onSync: widget.syncOutbox,
          ),
        )),
      );
    }
    if (waiting > 0) {
      return _Check.wait(
        key: const Key('submit.outboxCheck'),
        text: '${_payments(waiting)} on this phone '
            '(${_heldTotal().format()}) · sent when you submit',
      );
    }
    return const _Check.ok(
      key: Key('submit.outboxCheck'),
      text: 'Nothing waiting on this phone',
    );
  }
}
