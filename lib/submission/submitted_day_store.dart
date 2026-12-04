part of 'day_closure.dart';

abstract interface class SubmittedDayStore {
  Future<SubmittedDay?> read();
  Future<void> save(SubmittedDay day);
  Future<void> clear();
}
