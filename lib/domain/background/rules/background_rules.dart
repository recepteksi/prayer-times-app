import 'package:prayer_times_tv/core/constants/char_constants.dart';

/// What a background photo's id may be: lower-case words joined by dashes,
/// as the site's photo list gives them (`autumn-path`).
///
/// The id becomes a file name in the photo folder, so [clean] turns anything
/// else (a `/`, `..`, upper case) into no photo: a settings file or a paired
/// phone can then never point the board at a file outside that folder.
abstract final class BackgroundRules {
  static final RegExp _id = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

  static String clean(String id) => _id.hasMatch(id) ? id : CharConstants.empty;
}
