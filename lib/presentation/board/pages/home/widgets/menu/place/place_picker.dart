import 'package:either_dart/either.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/place/place_level.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/place/place_levels.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_sheet_header.dart';

/// Country → province → district chooser inside the settings panel
/// ([PlaceLevels] says which list leads where). The remote's keys are handled
/// here — the grid moves by hand, because the TV lost the focus with the
/// default traversal; Back goes one list back, then closes. [countries],
/// [provinces] and [districts] load the lists; [current] is focused first.
///
/// With [touch] (phones and tablets) it is the body of the bottom sheet: a
/// header with ← (one list back, then [onClose]) and ✕ ([onExit], the whole
/// sheet), two columns of finger-sized cells, as tall as the sheet allows.
class PlacePicker extends StatefulWidget {
  const PlacePicker({
    required this.countries,
    required this.provinces,
    required this.districts,
    required this.current,
    required this.onPicked,
    required this.onClose,
    super.key,
    this.touch = false,
    this.onExit,
  });

  final Future<List<CountryEntity>> Function() countries;
  final Future<Either<Failure, List<ProvinceEntity>>> Function(CountryEntity)
  provinces;
  final Future<Either<Failure, List<PlaceEntity>>> Function(ProvinceEntity)
  districts;
  final PlaceEntity current;
  final ValueChanged<PlaceEntity> onPicked;
  final VoidCallback onClose;
  final bool touch;
  final VoidCallback? onExit;

  @override
  State<PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<PlacePicker> {
  static const int _columns = 3;
  static const int _touchColumns = 2;
  static const double _touchLoadingHeight = 120;
  static const double _gridHeight = 470;
  static const double _cellWidth = 172;
  static const double _centre = .5;

  late final PlaceLevels _levels = PlaceLevels(
    countries: widget.countries,
    provinces: widget.provinces,
    districts: widget.districts,
    current: widget.current,
    onPicked: widget.onPicked,
    open: _open,
    letters: !widget.touch,
  );
  final List<PlaceLevel> _path = <PlaceLevel>[];
  List<(String, VoidCallback, bool)>? _cells;
  List<FocusNode> _nodes = const <FocusNode>[];
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _open(_levels.first());
  }

  @override
  void dispose() {
    for (final FocusNode n in _nodes) {
      n.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _open(PlaceLevel level) {
    if (!mounted) return;
    _path.add(level);
    _show(level);
  }

  Future<void> _show(PlaceLevel level) async {
    setState(() {
      _cells = null;
      _resetNodes(ValueConstants.zero);
    });
    final List<(String, VoidCallback, bool)> cells = await level.load();
    if (!mounted || _path.lastOrNull != level) return;
    final int at =
        level.at ?? cells.indexWhere(((String, VoidCallback, bool) c) => c.$3);
    setState(() {
      _cells = cells;
      _resetNodes(cells.length);
    });
    _focus(at < ValueConstants.zero ? ValueConstants.zero : at);
  }

  void _choose(int i) {
    _path.last.at = i;
    _cells![i].$2();
  }

  void _resetNodes(int count) {
    for (final FocusNode n in _nodes) {
      n.dispose();
    }
    _nodes = List<FocusNode>.generate(count, (_) => FocusNode());
  }

  void _focus(int i) {
    void go() {
      if (!mounted || i >= _nodes.length) return;
      _nodes[i].requestFocus();
      final BuildContext? ctx = _nodes[i].context;
      if (ctx != null) Scrollable.ensureVisible(ctx, alignment: _centre);
    }

    if (i < _nodes.length && _nodes[i].context != null) {
      go();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => go());
    }
  }

  void _back() {
    _path.removeLast();
    final PlaceLevel? before = _path.lastOrNull;
    if (before == null) {
      widget.onClose();
    } else {
      _show(before);
    }
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey k = e.logicalKey;
    if (k == LogicalKeyboardKey.goBack || k == LogicalKeyboardKey.escape) {
      _back();
      return KeyEventResult.handled;
    }
    final int step = switch (k) {
      LogicalKeyboardKey.arrowRight => ValueConstants.one,
      LogicalKeyboardKey.arrowLeft => ValueConstants.minusOne,
      LogicalKeyboardKey.arrowDown => _columns,
      LogicalKeyboardKey.arrowUp => -_columns,
      _ => ValueConstants.zero,
    };
    if (step == ValueConstants.zero || _nodes.isEmpty) {
      return KeyEventResult.ignored;
    }
    final int i = _nodes.indexWhere((FocusNode n) => n.hasFocus);
    _focus(
      i < ValueConstants.zero
          ? ValueConstants.zero
          : (i + step).clamp(
              ValueConstants.zero,
              _nodes.length - ValueConstants.one,
            ),
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final List<(String, VoidCallback, bool)>? cells = _cells;
    final String title = _path.lastOrNull?.title ?? strings.chooseProvince;
    final Widget wait = Center(
      child: AppText(
        strings.loadingList,
        style: const TextStyle(
          color: AppPalette.muted,
          fontSize: AppSizes.textButton,
        ),
      ),
    );
    final String? hint = _path.lastOrNull?.hint;
    final Widget grid = SingleChildScrollView(
      key: ObjectKey(_path.lastOrNull),
      controller: _scroll,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) => Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: <Widget>[
            for (final (int i, (String label, _, _))
                in (cells ?? const <(String, VoidCallback, bool)>[]).indexed)
              SizedBox(
                width: widget.touch
                    ? (box.maxWidth - AppSpacing.s) / _touchColumns
                    : _cellWidth,
                child: AppButton(
                  label: label,
                  focusNode: _nodes[i],
                  onPressed: () => _choose(i),
                  size: widget.touch
                      ? AppButtonSizeEnum.touch
                      : AppButtonSizeEnum.place,
                ),
              ),
          ],
        ),
      ),
    );
    if (widget.touch) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PhoneSheetHeader(
            title: title,
            onBack: _back,
            onClose: widget.onExit ?? widget.onClose,
          ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
              child: AppText(
                hint,
                style: const TextStyle(
                  color: AppPalette.muted,
                  fontSize: AppSizes.textBody,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.s),
          if (cells == null)
            SizedBox(height: _touchLoadingHeight, child: wait)
          else
            Flexible(child: grid),
        ],
      );
    }
    return Focus(
      onKeyEvent: _onKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppText(
            title,
            style: const TextStyle(
              color: AppPalette.ink,
              fontSize: AppSizes.textPickerTitle,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText(
            hint == null ? strings.pickerHint : '${strings.pickerHint} $hint',
            style: const TextStyle(
              color: AppPalette.muted,
              fontSize: AppSizes.textSmall,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SizedBox(height: _gridHeight, child: cells == null ? wait : grid),
        ],
      ),
    );
  }
}
