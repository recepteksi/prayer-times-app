/// Phones and tablets are used by touch, not by a remote: while [on], texts
/// that name the remote's keys (OK, ▲, the arrows) use their touch wording
/// (the `…Touch` ARB keys). The home page sets it from the device each build.
abstract final class TouchWording {
  static bool on = false;
}
