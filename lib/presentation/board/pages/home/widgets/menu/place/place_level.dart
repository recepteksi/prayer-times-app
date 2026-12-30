import 'package:flutter/foundation.dart';

/// One list of the place picker: its [title] and how to [load] its cells,
/// each a label, what choosing it does and whether it is the board's own
/// place. [at] is the cell to come back to,
/// [hint] a line under the title.
class PlaceLevel {
  PlaceLevel({required this.title, required this.load, this.hint});

  final String title;
  final Future<List<(String, VoidCallback, bool)>> Function() load;
  final String? hint;
  int? at;
}
