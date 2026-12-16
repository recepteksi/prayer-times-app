import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_passage_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/passage_view.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/section_label.dart';

/// A calm card holding one passage under its section label.
class PassageCard extends StatelessWidget {
  const PassageCard({
    super.key,
    required this.label,
    required this.passage,
    required this.textSize,
    this.card = true,
  });

  final String label;
  final DailyPassageReadModel passage;
  final double textSize;
  final bool card;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        SectionLabel(label, size: textSize * .62),
        SizedBox(height: textSize * .25),
        Expanded(
          child: Center(child: PassageView(passage, textSize: textSize)),
        ),
      ],
    );
    if (!card && !AppPalette.photo) return content;
    return Container(
      padding: EdgeInsets.fromLTRB(
        textSize * .4,
        textSize * .3,
        textSize * .4,
        textSize * .3,
      ),
      decoration: BoxDecoration(
        color: AppPalette.photo
            ? AppPalette.box
            : AppPalette.tinted(AppPalette.cardShade).withValues(alpha: .55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppPalette.white.withValues(alpha: .08)),
      ),
      child: content,
    );
  }
}
