part of 'history_screen.dart';

class _HistoryScreenState extends State<HistoryScreen> {
  HistoryFilter _filter = HistoryFilter.all;
  int _daysBack = 0;

  final _days = <String, _Day>{};
  List<DaySubmission>? _submissions;

  @override
  void initState() {
    super.initState();
    // After the first frame: loading starts with a setState.
    if (widget.active) {
      _afterFrame(_load);
    }
  }

  @override
  void didUpdateWidget(HistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Each time the tab is opened, the shown day is downloaded again.
    if (widget.active && !oldWidget.active) {
      _afterFrame(() => _load(force: true));
    }
  }

  void _afterFrame(Future<void> Function() load) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        load();
      }
    });
  }

  /// The shown day, as a UTC midnight (Accra time is UTC).
  DateTime get _day {
    final now = widget.now().toUtc();
    return DateTime.utc(now.year, now.month, now.day)
        .subtract(Duration(days: _daysBack));
  }

  Future<void> _load({bool force = false}) async {
    final day = _day;
    final key = backendDate(day);
    final known = _days[key];
    if (!force && known != null && (known.summary != null || known.loading)) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _days[key] = _Day(summary: known?.summary, loading: true);
    });

    _Day result;
    try {
      final summary = await widget.api.fetchDaySummary(day: day);
      result = _Day(summary: summary);
    } catch (error) {
      result = _Day(summary: known?.summary, error: error);
    }
    List<DaySubmission>? submissions = _submissions;
    if (force || submissions == null) {
      try {
        submissions = await widget.api.fetchSubmissions();
      } catch (_) {
        // The payments still show; the submission line waits for the next
        // download.
      }
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _days[key] = result;
      _submissions = submissions;
    });
  }

  void _step(int days) {
    final next = _daysBack + days;
    if (next < 0 || next >= HistoryScreen.daysShown) {
      return;
    }
    setState(() => _daysBack = next);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final day = _day;
    final state = _days[backendDate(day)];
    final summary = state?.summary;
    final payments = [
      for (final p in summary?.payments ?? const <CollectorPayment>[])
        if (_filter.matches(p)) p,
    ];
    final submission = _submissionOn(day);

    // The wash runs under the status bar, so its icons follow the wash.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: () => _load(force: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              _HistoryHeader(
                dayLabel: historyDayLabel(day, _daysBack),
                countLabel: summary == null
                    ? (state?.loading ?? true ? 'Loading…' : '–')
                    : paymentCountLabel(_filteredCount(summary)),
                total: summary == null ? null : _filteredTotal(summary),
                onPrevious: _daysBack < HistoryScreen.daysShown - 1
                    ? () => _step(1)
                    : null,
                onNext: _daysBack > 0 ? () => _step(-1) : null,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final filter in HistoryFilter.values)
                          ChoiceChip(
                            key: Key('history.filter.${filter.name}'),
                            label: Text(filter.label),
                            selected: filter == _filter,
                            onSelected: (_) =>
                                setState(() => _filter = filter),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (state?.error != null) ...[
                      _LoadError(
                        error: state!.error!,
                        onRetry: () => _load(force: true),
                      ),
                      const SizedBox(height: 12),
                    ],
                    // Only while a download runs: the tab sits offstage in
                    // an IndexedStack, where a spinner would keep animating.
                    if (summary == null && (state?.loading ?? false))
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (summary != null && payments.isEmpty)
                      _EmptyHistory(
                        filter: _filter,
                        today: _daysBack == 0,
                      )
                    else if (payments.isNotEmpty)
                      _PaymentList(payments: payments, now: widget.now()),
                    if (submission != null) ...[
                      const SizedBox(height: 12),
                      _SubmissionCard(submission: submission),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _filteredCount(CollectorDaySummary summary) => _filter == HistoryFilter.all
      ? summary.count
      : summary.payments.where(_filter.matches).length;

  Cedis _filteredTotal(CollectorDaySummary summary) => switch (_filter) {
        HistoryFilter.all => summary.total,
        HistoryFilter.deposits => summary.savingsTotal,
        HistoryFilter.shares => summary.sharesTotal,
      };

  /// The latest submission made on [day] (Accra time, UTC).
  DaySubmission? _submissionOn(DateTime day) {
    for (final s in _submissions ?? const <DaySubmission>[]) {
      final at = s.submittedAt?.toUtc();
      if (at != null &&
          at.year == day.year &&
          at.month == day.month &&
          at.day == day.day) {
        return s;
      }
    }
    return null;
  }
}
