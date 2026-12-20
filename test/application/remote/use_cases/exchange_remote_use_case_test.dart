import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/application/remote/use_cases/answer_phone_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/change_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/exchange_remote_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/listen_lan_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/open_pairing_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/publish_remote_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/read_remote_message_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/refresh_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/take_remote_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/tvs/link_tv_use_case.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_colors_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';
import 'package:prayer_times_tv/infrastructure/remote/services/remote_cipher_service.dart';

import 'remote_fakes.dart';

/// The board's minute with its phones: a phone's change reaches `apply`
/// once, the board's settings after it are reported under the place's name,
/// and a minute with nothing new applies nothing.
void main() {
  final RemoteCipherService cipher = RemoteCipherService();
  late FakeSite site;
  late FakeStore tvStore;
  late FakeStore phoneStore;
  late ExchangeRemoteUseCase exchange;
  late BoardSettingsReadModel board;
  late List<Map<String, Object?>> applied;
  final DateTime t0 = DateTime.utc(2026, 12, 19, 12);

  Future<void> minute(DateTime at) => exchange(
    apply: (Map<String, Object?> patch) async {
      applied.add(patch);
      board = SettingsMapRules.merge(board, patch);
    },
    shows: () => board,
    now: at,
  );

  LinkedTvReadModel phoneTv() => phoneStore.linked.single;

  setUp(() async {
    site = FakeSite();
    tvStore = FakeStore();
    phoneStore = FakeStore();
    board = BoardSettingsReadModel.defaults;
    applied = <Map<String, Object?>>[];
    final ListenLanUseCase lan = ListenLanUseCase(site.lan);
    exchange = ExchangeRemoteUseCase(
      TakeRemoteUseCase(tvStore, site, ReadRemoteMessageUseCase(cipher), lan),
      PublishRemoteUseCase(tvStore, cipher, site),
      lan,
    );
    final String link = (await OpenPairingUseCase(tvStore, cipher, site)(
      now: t0,
    ))!;
    await LinkTvUseCase(phoneStore, cipher, site)(link);
    await minute(t0);
    AnswerPhoneUseCase(tvStore)(tvStore.kept!.waiting.single.id, accept: true);
    await minute(t0.add(const Duration(minutes: 1)));
    await RefreshTvUseCase(phoneStore, cipher, site)(
      phoneTv().tvId,
      now: t0.add(const Duration(minutes: 1)),
    );
    expect(applied, isEmpty, reason: 'pairing changes no setting');
  });

  test('a change is applied once and reported back', () async {
    expect(
      await ChangeTvUseCase(phoneStore, cipher, site, site.lan)(
        phoneTv().tvId,
        <String, Object?>{'colors': BoardColorsEnum.values.last.name},
      ),
      isTrue,
    );
    await minute(t0.add(const Duration(minutes: 2)));
    expect(applied, <Map<String, Object?>>[
      <String, Object?>{'colors': BoardColorsEnum.values.last.name},
    ]);
    expect(board.colors, BoardColorsEnum.values.last);

    final LinkedTvReadModel? seen = await RefreshTvUseCase(
      phoneStore,
      cipher,
      site,
    )(phoneTv().tvId, now: t0.add(const Duration(minutes: 3)));
    expect(seen!.busy, isFalse, reason: 'the TV applied the last change');
    expect(seen.label, board.place.label);
    expect(seen.settings['colors'], BoardColorsEnum.values.last.name);

    await minute(t0.add(const Duration(minutes: 4)));
    expect(applied, hasLength(1), reason: 'nothing new, nothing applied');
  });

  test('a minute with no change applies nothing', () async {
    await minute(t0.add(const Duration(minutes: 2)));
    expect(applied, isEmpty);
  });
}
