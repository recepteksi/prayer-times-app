import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/design_name_pill.dart';

/// Seen on the TV emulator (2026-12-30): "Hava durumu (0/9)".
void main() {
  testWidgets('a screen outside the counted ones shows no "0/9"', (
    WidgetTester tester,
  ) async {
    for (final (ScreenDesignEnum design, bool counted)
        in const <(ScreenDesignEnum, bool)>[
          (ScreenDesignEnum.classic, true),
          (ScreenDesignEnum.quranBand, true),
          (ScreenDesignEnum.weather, false),
          (ScreenDesignEnum.announcement, false),
        ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            children: <Widget>[
              DesignNamePill(design: design, withModes: false),
            ],
          ),
        ),
      );
      expect(
        find.textContaining('/'),
        counted ? findsOneWidget : findsNothing,
        reason: '$design',
      );
    }
  });
}
