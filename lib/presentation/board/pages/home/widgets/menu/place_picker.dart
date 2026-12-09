import 'package:either_dart/either.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/touch_wording.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// Province → district chooser inside the settings panel. The remote's keys
/// are handled here — the grid moves by hand, because the TV lost the focus
/// with the default traversal; Back goes from the districts to the
/// provinces, then closes. [provinces] and [districts] load the lists (the
/// live Diyanet list, or the bundled one offline); [current] is focused
/// first.
class PlacePicker extends StatefulWidget {
  const PlacePicker({
    required this.provinces,
    required this.districts,
    required this.current,
    required this.onPicked,
    required this.onClose,
    super.key,
  });

  final Future<Either<Failure, List<ProvinceEntity>>> Function() provinces;
  final Future<Either<Failure, List<PlaceEntity>>> Function(ProvinceEntity)
  districts;
  final PlaceEntity current;
  final ValueChanged<PlaceEntity> onPicked;
  final VoidCallback onClose;

  @override
  State<PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<PlacePicker> {
  static const int _columns = 3;
  static const double _gridHeight = 470;
  static const double _cellWidth = 172;
  static const double _centre = .5;

  List<ProvinceEntity>? _provinces;
  ProvinceEntity? _province;
  List<PlaceEntity>? _districts;
  List<FocusNode> _nodes = const <FocusNode>[];
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _showProvinces();
  }

  @override
  void dispose() {
    for (final FocusNode n in _nodes) {
      n.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _showProvinces() async {
    final List<ProvinceEntity> list =
        _provinces ??
        (await widget.provinces()).fold(
          (_) => const <ProvinceEntity>[],
          (List<ProvinceEntity> l) => l,
        );
    if (!mounted) return;
    final int at = list.indexWhere(
      (ProvinceEntity p) =>
          p.name == (_province?.name ?? widget.current.province),
    );
    setState(() {
      _provinces = list;
      _province = null;
      _districts = null;
      _resetNodes(list.length);
    });
    _focus(at < ValueConstants.zero ? ValueConstants.zero : at);
  }

  Future<void> _showDistricts(ProvinceEntity p) async {
    setState(() {
      _province = p;
      _districts = null;
      _resetNodes(ValueConstants.zero);
    });
    final List<PlaceEntity> list = (await widget.districts(p))
        .fold((_) => const <PlaceEntity>[], (List<PlaceEntity> l) => l);
    if (!mounted || _province != p) return;
    final int at = list.indexWhere((PlaceEntity d) => d == widget.current);
    setState(() {
      _districts = list;
      _resetNodes(list.length);
    });
    _focus(at < ValueConstants.zero ? ValueConstants.zero : at);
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

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey k = e.logicalKey;
    if (k == LogicalKeyboardKey.goBack || k == LogicalKeyboardKey.escape) {
      if (_province != null) {
        _showProvinces();
      } else {
        widget.onClose();
      }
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
    final ProvinceEntity? province = _province;
    final List<(String, VoidCallback)> items = province == null
        ? <(String, VoidCallback)>[
            for (final ProvinceEntity p
                in _provinces ?? const <ProvinceEntity>[])
              (PlaceRules.title(p.name), () => _showDistricts(p)),
          ]
        : <(String, VoidCallback)>[
            for (final PlaceEntity d in _districts ?? const <PlaceEntity>[])
              (PlaceRules.title(d.district), () => widget.onPicked(d)),
          ];
    final bool loading = province == null
        ? _provinces == null
        : _districts == null;
    return Focus(
      onKeyEvent: _onKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppText(
            province == null
                ? strings.chooseProvince
                : strings.chooseDistrict(PlaceRules.title(province.name)),
            style: const TextStyle(
              color: AppPalette.ink,
              fontSize: AppSizes.textPickerTitle,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText(
            TouchWording.on ? strings.pickerHintTouch : strings.pickerHint,
            style: const TextStyle(
              color: AppPalette.muted,
              fontSize: AppSizes.textSmall,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SizedBox(
            height: _gridHeight,
            child: loading
                ? Center(
                    child: AppText(
                      strings.loadingList,
                      style: const TextStyle(
                        color: AppPalette.muted,
                        fontSize: AppSizes.textButton,
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    controller: _scroll,
                    child: Wrap(
                      spacing: AppSpacing.s,
                      runSpacing: AppSpacing.s,
                      children: <Widget>[
                        for (final (int i, (String label, VoidCallback action))
                            in items.indexed)
                          SizedBox(
                            width: _cellWidth,
                            child: AppButton(
                              label: label,
                              focusNode: _nodes[i],
                              onPressed: action,
                              size: AppButtonSizeEnum.place,
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
