import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/remote/enums/tv_presence_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_keys_read_model.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 12, 23, 12);
  const LinkedTvReadModel tv = LinkedTvReadModel(
    tvId: 'tv',
    tvKey: 'key',
    phoneId: 'phone',
    keys: RemoteKeysReadModel(secret: 's', key: 'k'),
    code: 'ABC234',
  );
  LinkedTvReadModel seen(int secondsAgo) => tv.copyWith(
    askedAt: now,
    seenAt: now.subtract(Duration(seconds: secondsAgo)),
  );

  test('a TV that asks once a minute is online, also after a missed turn', () {
    expect(seen(0).presenceAt(now), TvPresenceEnum.online);
    expect(seen(61).presenceAt(now), TvPresenceEnum.online);
    expect(seen(140).presenceAt(now), TvPresenceEnum.online);
  });

  test('a TV that stopped asking, or never asked, is offline', () {
    expect(seen(151).presenceAt(now), TvPresenceEnum.offline);
    expect(tv.copyWith(askedAt: now).presenceAt(now), TvPresenceEnum.offline);
  });

  test('without a fresh answer the phone does not claim to know', () {
    expect(tv.presenceAt(now), TvPresenceEnum.unknown);
    expect(
      seen(0).copyWith(notAsked: true).presenceAt(now),
      TvPresenceEnum.unknown,
    );
    expect(
      seen(0).presenceAt(now.add(const Duration(hours: 5))),
      TvPresenceEnum.unknown,
      reason: 'an old answer says nothing about now',
    );
  });
}
