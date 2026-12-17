part of 'fakes.dart';

class FakeBackgroundScheduler implements BackgroundScheduler {
  int periodic = 0;
  final once = <String, Duration>{};

  @override
  Future<void> ensurePeriodic() async {
    periodic++;
  }

  @override
  Future<void> scheduleOnce(String key, Duration delay) async {
    once[key] = delay;
  }
}
