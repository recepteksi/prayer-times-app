import 'package:prayer_times_tv/core/base/base_guard.dart';

/// A service: work done for the domain (the device, updates, downloads). It
/// writes the happy path; every call that can fail goes through a
/// `BaseGuard` door, so its callers get an `Either` or a safe fallback,
/// never a throw.
abstract class BaseService with BaseGuard {
  const BaseService();
}
