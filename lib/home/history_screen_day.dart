part of 'history_screen.dart';

class _Day {
  const _Day({this.summary, this.loading = false, this.error});

  final CollectorDaySummary? summary;
  final bool loading;
  final Object? error;
}
