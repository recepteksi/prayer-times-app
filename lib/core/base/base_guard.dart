import 'dart:async';
import 'dart:developer' as developer;

import 'package:either_dart/either.dart';
import 'package:meta/meta.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';

/// The only place the app catches an error: `tool/check_structure.dart`
/// refuses a `catch` (or `catchError`) anywhere else.
///
/// Repositories and services (`BaseRepository`, `BaseService`) write only the
/// happy path and hand it to one of four doors:
///
/// * [guard] / [guardSync]: a throw becomes `Left(failure)`, for callers that
///   must know it failed (a download, a place switch);
/// * [guardOr] / [guardSyncOr]: a throw becomes the `fallback`, for work that
///   may quietly fail (an unreadable file is skipped, an unanswered device
///   call takes the defaults).
///
/// Every throw is logged with its stack, so nothing fails silently in
/// development. `onFailure` tidies up after a failed [guard] (a half-written
/// file). Platform bridges and plugins below simply throw; what nothing
/// guards, a real bug, reaches the global hooks set at start.
abstract mixin class BaseGuard {
  static const String _log = 'prayer_times_tv';

  @nonVirtual
  Future<Either<Failure, T>> guard<T>(
    Future<T> Function() body,
    Failure failure, {
    FutureOr<void> Function()? onFailure,
  }) async {
    try {
      return Right<Failure, T>(await body());
    } catch (e, s) {
      _report(e, s);
      await onFailure?.call();
      return Left<Failure, T>(failure);
    }
  }

  @nonVirtual
  Either<Failure, T> guardSync<T>(T Function() body, Failure failure) {
    try {
      return Right<Failure, T>(body());
    } catch (e, s) {
      _report(e, s);
      return Left<Failure, T>(failure);
    }
  }

  @nonVirtual
  Future<T> guardOr<T>(Future<T> Function() body, T fallback) async {
    try {
      return await body();
    } catch (e, s) {
      _report(e, s);
      return fallback;
    }
  }

  @nonVirtual
  T guardSyncOr<T>(T Function() body, T fallback) {
    try {
      return body();
    } catch (e, s) {
      _report(e, s);
      return fallback;
    }
  }

  void _report(Object error, StackTrace stack) => developer.log(
    '$runtimeType: $error',
    name: _log,
    error: error,
    stackTrace: stack,
  );
}
