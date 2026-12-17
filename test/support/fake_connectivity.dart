part of 'fakes.dart';

class FakeConnectivity implements ConnectivityWatcher {
  final controller = StreamController<bool>.broadcast();

  @override
  Stream<bool> get changes => controller.stream;
}
