import 'package:prayer_times_tv/core/base/base_guard.dart';

/// A repository: data kept or fetched for the domain. It writes the happy
/// path; every call that can fail goes through a `BaseGuard` door, so its
/// callers get an `Either` or a safe fallback, never a throw.
abstract class BaseRepository with BaseGuard {
  const BaseRepository();
}
