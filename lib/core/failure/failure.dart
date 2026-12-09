/// Why something could not be done, in terms the layers above can act on.
///
/// Every variant lives in this file because Dart requires a `sealed` type's
/// subtypes to share its library — the one place the "one declaration per
/// file" rule gives way. What that buys is an exhaustive `switch` at the UI
/// edge: a new failure kind is a compile error wherever the board decides what
/// to say.
///
/// A [Failure] carries a [messageKey] (a `FailureMessageKey`), never a
/// sentence: the board's words live only in the ARB files.
sealed class Failure {
  const Failure(this.messageKey);

  final String messageKey;
}

/// The TV could not reach the internet, or the server answered with nothing
/// usable.
final class NetworkFailure extends Failure {
  const NetworkFailure(super.messageKey);
}

/// The TV's own storage could not be read or written. The board carries on
/// with what it has (bundled data, defaults).
final class StorageFailure extends Failure {
  const StorageFailure(super.messageKey);
}

/// The thing asked for is not available in this build or on this platform.
final class UnavailableFailure extends Failure {
  const UnavailableFailure(super.messageKey);
}
