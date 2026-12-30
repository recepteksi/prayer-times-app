import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/board/enums/sky_phase_enum.dart';
import 'package:prayer_times_tv/domain/board/enums/tile_state_enum.dart';

/// Today's six times measured against now, computed once a minute.
///
/// [minutes] are imsak … isha in minutes after midnight; [currentIndex] is the
/// period now (null before imsak); [nextIndex] the next time today (null after
/// isha, when [next] is tomorrow's imsak); [nextNameIndex] names [next];
/// [justEnteredIndex] is a prayer time that began under ten minutes ago
/// (never sunrise); [phase] is the sky. [clockChange] is how much the clocks
/// jump between now and [next] (daylight saving). [stateOf] is how row `i` is
/// highlighted.
final class ScheduleReadModel extends BaseReadModel {
  const ScheduleReadModel({
    required this.minutes,
    required this.currentIndex,
    required this.nextIndex,
    required this.next,
    required this.nextNameIndex,
    required this.justEnteredIndex,
    required this.phase,
    this.clockChange = Duration.zero,
  });

  final List<int> minutes;
  final int? currentIndex;
  final int? nextIndex;
  final DateTime next;
  final int nextNameIndex;
  final int? justEnteredIndex;
  final SkyPhaseEnum phase;
  final Duration clockChange;

  ScheduleReadModel withClockChange(Duration change) => ScheduleReadModel(
    minutes: minutes,
    currentIndex: currentIndex,
    nextIndex: nextIndex,
    next: next,
    nextNameIndex: nextNameIndex,
    justEnteredIndex: justEnteredIndex,
    phase: phase,
    clockChange: change,
  );

  TileStateEnum stateOf(int i) => i == currentIndex
      ? TileStateEnum.current
      : i == nextIndex
      ? TileStateEnum.next
      : (currentIndex != null && i < currentIndex!)
      ? TileStateEnum.past
      : TileStateEnum.upcoming;

  @override
  List<Object?> get props => <Object?>[
    minutes,
    currentIndex,
    nextIndex,
    next,
    nextNameIndex,
    justEnteredIndex,
    phase,
    clockChange,
  ];
}
