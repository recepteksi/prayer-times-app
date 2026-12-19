import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/core/constants/failure_message_key.dart';
import 'package:prayer_times_tv/domain/board/enums/board_message_enum.dart';

/// A failed "use my location" names its own line; anything else is the
/// general failure.
void main() {
  test('each location failure has its line', () {
    expect(
      BoardMessageEnum.ofLocation(FailureMessageKey.locationDenied),
      BoardMessageEnum.locationDenied,
    );
    expect(
      BoardMessageEnum.ofLocation(FailureMessageKey.locationOff),
      BoardMessageEnum.locationOff,
    );
    expect(
      BoardMessageEnum.ofLocation(FailureMessageKey.locationOutside),
      BoardMessageEnum.locationOutside,
    );
    expect(
      BoardMessageEnum.ofLocation('anything else'),
      BoardMessageEnum.locationFailed,
    );
  });
}
