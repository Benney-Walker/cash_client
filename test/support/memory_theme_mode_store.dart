part of 'fakes.dart';

/// In-memory [ThemeModeStore] for tests. Set [failSaves] to make every save
/// throw.
class MemoryThemeModeStore implements ThemeModeStore {
  MemoryThemeModeStore([this.mode]);

  ThemeMode? mode;
  bool failSaves = false;

  @override
  Future<ThemeMode?> read() async => mode;

  @override
  Future<void> save(ThemeMode mode) async {
    if (failSaves) {
      throw StateError('disk full');
    }
    this.mode = mode;
  }
}
