part of 'fakes.dart';

class MemorySubmittedDayStore implements SubmittedDayStore {
  SubmittedDay? day;

  @override
  Future<SubmittedDay?> read() async => day;

  @override
  Future<void> save(SubmittedDay day) async {
    this.day = day;
  }

  @override
  Future<void> clear() async {
    day = null;
  }
}
