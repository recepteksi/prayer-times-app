import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/application/remote/use_cases/answer_phone_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/change_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/close_pairing_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/listen_lan_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/open_pairing_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/publish_remote_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/read_remote_message_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/refresh_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/remove_phone_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/take_remote_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/tvs/forget_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/tvs/link_tv_use_case.dart';
import 'package:prayer_times_tv/domain/remote/enums/link_result_enum.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/enums/remote_message_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_inbox_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_link_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';
import 'package:prayer_times_tv/infrastructure/remote/services/remote_cipher_service.dart';

import 'remote_fakes.dart';

/// A TV with its use cases, sharing [site].
final class _Tv {
  _Tv(this.site);

  static final RemoteCipherService cipher = RemoteCipherService();
  final FakeSite site;
  final FakeStore store = FakeStore();
  late final OpenPairingUseCase open = OpenPairingUseCase(store, cipher, site);
  late final ClosePairingUseCase close = ClosePairingUseCase(store);
  late final ListenLanUseCase lan = ListenLanUseCase(site.lan);
  late final TakeRemoteUseCase take = TakeRemoteUseCase(
    store,
    site,
    ReadRemoteMessageUseCase(cipher),
    lan,
  );
  late final PublishRemoteUseCase publish = PublishRemoteUseCase(
    store,
    cipher,
    site,
  );
  late final AnswerPhoneUseCase answer = AnswerPhoneUseCase(store);
  late final RemovePhoneUseCase remove = RemovePhoneUseCase(store);
  Map<String, Object?> settings = <String, Object?>{'colors': 'navyGold'};

  RemoteTvReadModel get kept => store.kept!;

  /// The board's minute: take changes, apply them, report.
  Future<RemoteInboxReadModel> minute(DateTime now) async {
    final RemoteInboxReadModel inbox = await take(now: now, force: true);
    settings = <String, Object?>{...settings, ...inbox.patch};
    await publish(
      settings: settings,
      label: 'PENDİK',
      lan: lan.address,
      now: now,
    );
    return inbox;
  }
}

/// A phone with its use cases, sharing [site].
final class _Phone {
  _Phone(this.site);

  final FakeSite site;
  final FakeStore store = FakeStore();
  late final LinkTvUseCase link = LinkTvUseCase(store, _Tv.cipher, site);
  late final RefreshTvUseCase refresh = RefreshTvUseCase(
    store,
    _Tv.cipher,
    site,
  );
  late final ChangeTvUseCase change = ChangeTvUseCase(
    store,
    _Tv.cipher,
    site,
    site.lan,
  );
  late final ForgetTvUseCase forget = ForgetTvUseCase(store, _Tv.cipher, site);

  LinkedTvReadModel get tv => store.linked.single;
}

final DateTime _t0 = DateTime.utc(2026, 12, 19, 12);

DateTime _at(int minutes) => _t0.add(Duration(minutes: minutes));

void main() {
  late FakeSite site;
  late _Tv tv;
  late _Phone phone;

  setUp(() {
    site = FakeSite();
    tv = _Tv(site);
    phone = _Phone(site);
  });

  /// Pairing opened, the phone scanned, the owner accepted, the TV reported.
  Future<void> paired() async {
    final String link = (await tv.open(now: _t0))!;
    expect(await phone.link(link), LinkResultEnum.sent);
    await tv.minute(_at(1));
    tv.answer(tv.kept.waiting.single.id, accept: true);
    await tv.publish(
      settings: tv.settings,
      label: 'PENDİK',
      now: _at(1),
      force: true,
    );
    await phone.refresh(phone.tv.tvId, now: _at(1));
  }

  group('pairing', () {
    test('scan, accept on the TV with matching codes, then linked', () async {
      final String? link = await tv.open(now: _t0);
      expect(
        link,
        startsWith('v1.'),
        reason: 'the app\'s code, no web address',
      );
      expect(await phone.link(link!), LinkResultEnum.sent);
      expect(phone.tv.status, LinkedTvStatusEnum.waiting);

      final RemoteInboxReadModel inbox = await tv.minute(_at(1));
      expect(inbox.joined, isTrue);
      expect(
        tv.kept.waiting.single.code,
        phone.tv.code,
        reason: 'both screens show the same code',
      );
      expect(
        tv.kept.phones,
        isEmpty,
        reason: 'nothing before the owner says yes',
      );

      expect(tv.answer(tv.kept.waiting.single.id, accept: true), isTrue);
      expect(tv.kept.phones.single.code, phone.tv.code);
      await tv.publish(
        settings: tv.settings,
        label: 'PENDİK',
        now: _at(1),
        force: true,
      );
      final LinkedTvReadModel? after = await phone.refresh(
        phone.tv.tvId,
        now: _at(2),
      );
      expect(after?.status, LinkedTvStatusEnum.linked);
      expect(after?.settings, tv.settings);
      expect(after?.label, 'PENDİK');
    });

    test('a TV must be online to show a QR', () async {
      site.online = false;
      expect(await tv.open(now: _t0), isNull);
      site.online = true;
      expect(await tv.open(now: _t0), isNotNull);
    });

    test(
      'each opening makes a new pairing key; the TV keeps its own id',
      () async {
        final RemoteLinkReadModel a = RemoteRules.parse(
          (await tv.open(now: _t0))!,
        )!;
        final RemoteLinkReadModel b = RemoteRules.parse(
          (await tv.open(now: _t0))!,
        )!;
        expect(b.tvId, a.tvId);
        expect(b.tvKey, a.tvKey);
        expect(b.pairKey, isNot(a.pairKey));
      },
    );

    test('an old QR photo no longer pairs once a new pairing opened', () async {
      final String old = (await tv.open(now: _t0))!;
      await tv.open(now: _at(1));
      expect(
        await phone.link(old),
        LinkResultEnum.sent,
        reason: 'the site carries it…',
      );
      await tv.minute(_at(2));
      expect(tv.kept.waiting, isEmpty, reason: '…but the TV cannot open it');
    });

    test('nobody joins after pairing closed or ran out', () async {
      final String link = (await tv.open(now: _t0))!;
      tv.close();
      await phone.link(link);
      await tv.minute(_at(1));
      expect(tv.kept.waiting, isEmpty);

      final String again = (await tv.open(now: _t0))!;
      final _Phone late = _Phone(site);
      await late.link(again);
      await tv.minute(
        _t0.add(RemoteRules.pairFor + const Duration(seconds: 1)),
      );
      expect(tv.kept.waiting, isEmpty);
    });

    test(
      'a TV that keeps asking still refuses a join once pairing ran out',
      () async {
        await paired();
        final String link = RemoteRules.link(
          'https://site.test',
          RemoteLinkReadModel(
            tvId: tv.kept.id,
            tvKey: tv.kept.keys.key,
            pairKey: tv.kept.pairKey,
          ),
        );
        final _Phone late = _Phone(site);
        expect(await late.link(link), LinkResultEnum.sent);
        await tv.minute(
          _t0.add(RemoteRules.pairFor + const Duration(minutes: 1)),
        );
        expect(site.inbox[tv.kept.id], isNull, reason: 'the TV did ask');
        expect(tv.kept.waiting, isEmpty);
        expect(tv.kept.phones.length, 1);
      },
    );

    test('declined: the phone hears it and can only forget the TV', () async {
      final String link = (await tv.open(now: _t0))!;
      await phone.link(link);
      await tv.minute(_at(1));
      tv.answer(tv.kept.waiting.single.id, accept: false);
      await tv.minute(_at(2));
      final LinkedTvReadModel? after = await phone.refresh(
        phone.tv.tvId,
        now: _at(3),
      );
      expect(after?.status, LinkedTvStatusEnum.removed);
      expect(tv.kept.gone, isEmpty, reason: 'told once, then forgotten');
      expect(
        await phone.change(phone.tv.tvId, <String, Object?>{'font': 'serif'}),
        isFalse,
      );
      await phone.forget(phone.tv.tvId);
      expect(phone.store.linked, isEmpty);
    });

    test('a bad link or no internet keeps nothing on the phone', () async {
      expect(await phone.link('https://example.com'), LinkResultEnum.badLink);
      final String link = (await tv.open(now: _t0))!;
      site.online = false;
      expect(await phone.link(link), LinkResultEnum.offline);
      expect(phone.store.linked, isEmpty);
    });

    test('scanning the same TV twice asks again with the same keys', () async {
      final String link = (await tv.open(now: _t0))!;
      await phone.link(link);
      final LinkedTvReadModel first = phone.tv;
      await phone.link(link);
      expect(phone.store.linked.single, first);
      await tv.minute(_at(1));
      expect(tv.kept.waiting.length, 1, reason: 'one phone, one request');
    });

    test('at most a few phones wait at once', () async {
      final String link = (await tv.open(now: _t0))!;
      for (int i = 0; i < RemoteRules.maxWaiting + 3; i++) {
        await _Phone(site).link(link);
      }
      await tv.minute(_at(1));
      expect(tv.kept.waiting.length, RemoteRules.maxWaiting);
    });
  });

  group('changes from a paired phone', () {
    test('reach the TV at its next minute and come back as done', () async {
      await paired();
      expect(
        await phone.change(phone.tv.tvId, <String, Object?>{
          'announcement': 'Kermes',
          'design': 'announcement',
        }),
        isTrue,
      );
      expect(phone.tv.busy, isTrue);
      expect(
        phone.tv.shown['announcement'],
        'Kermes',
        reason: 'the phone shows the change at once',
      );

      final RemoteInboxReadModel inbox = await tv.minute(_at(2));
      expect(inbox.patch, <String, Object?>{
        'announcement': 'Kermes',
        'design': 'announcement',
      });
      final LinkedTvReadModel? after = await phone.refresh(
        phone.tv.tvId,
        now: _at(3),
      );
      expect(after?.busy, isFalse);
      expect(after?.settings['announcement'], 'Kermes');
      expect(after?.pending, isEmpty);
    });

    test(
      'several changes between two minutes all arrive, the last wins',
      () async {
        await paired();
        await phone.change(phone.tv.tvId, <String, Object?>{'font': 'a'});
        await phone.change(phone.tv.tvId, <String, Object?>{
          'font': 'b',
          'margin': 'm',
        });
        final RemoteInboxReadModel inbox = await tv.minute(_at(2));
        expect(inbox.patch, <String, Object?>{'font': 'b', 'margin': 'm'});
        expect(tv.kept.phones.single.seq, 2);
      },
    );

    // 2026-12-23: both read the same number before either was sent, so the TV
    // took the second for a copy of the first and dropped it.
    test('two changes made at the same moment both arrive', () async {
      await paired();
      final String id = phone.tv.tvId;
      expect(
        await Future.wait(<Future<bool>>[
          phone.change(id, <String, Object?>{'font': 'a'}),
          phone.change(id, <String, Object?>{'margin': 'm'}),
        ]),
        <bool>[true, true],
      );
      final RemoteInboxReadModel inbox = await tv.minute(_at(2));
      expect(inbox.patch, <String, Object?>{'font': 'a', 'margin': 'm'});
      expect(phone.tv.pending.keys, <String>['font', 'margin']);
    });

    test('a message played back again is ignored', () async {
      await paired();
      await phone.change(phone.tv.tvId, <String, Object?>{'font': 'a'});
      final RemoteEnvelopeReadModel copy = site.inbox[phone.tv.tvId]!.single;
      await tv.minute(_at(2));
      await phone.change(phone.tv.tvId, <String, Object?>{'font': 'b'});
      await tv.minute(_at(3));
      (site.inbox[phone.tv.tvId] ??= <RemoteEnvelopeReadModel>[]).add(copy);
      final RemoteInboxReadModel inbox = await tv.minute(_at(4));
      expect(inbox.patch, isEmpty);
      expect(tv.settings['font'], 'b');
    });

    test('a stranger who knows the ids cannot change anything', () async {
      await paired();
      final RemoteCipherService c = _Tv.cipher;
      final String tvId = phone.tv.tvId;
      final String pretend = phone.tv.phoneId;
      for (final RemoteEnvelopeReadModel forged in <RemoteEnvelopeReadModel>[
        RemoteEnvelopeReadModel(
          phone: pretend,
          kind: RemoteMessageEnum.set,
          body: c.sealFor(
            RemoteRules.set(99, <String, Object?>{'announcement': 'hacked'}),
            mySecret: c.newKeys().secret,
            theirKey: phone.tv.tvKey,
          ),
        ),
        RemoteEnvelopeReadModel(
          phone: 'someone',
          kind: RemoteMessageEnum.set,
          body: c.sealFor(
            RemoteRules.set(1, <String, Object?>{'announcement': 'hacked'}),
            mySecret: phone.tv.keys.secret,
            theirKey: phone.tv.tvKey,
          ),
        ),
        RemoteEnvelopeReadModel(
          phone: pretend,
          kind: RemoteMessageEnum.set,
          body: 'garbage',
        ),
      ]) {
        await site.send(tvId, forged);
      }
      final RemoteInboxReadModel inbox = await tv.minute(_at(2));
      expect(inbox.patch, isEmpty);
      expect(tv.settings.containsKey('announcement'), isFalse);
    });

    test(
      'the site sees no setting, text or key in anything it carried',
      () async {
        await paired();
        await phone.change(phone.tv.tvId, <String, Object?>{
          'announcement': 'Gizli duyuru',
        });
        await tv.minute(_at(2));
        for (final String carried in site.log) {
          expect(carried, isNot(contains('Gizli')));
          expect(carried, isNot(contains('navyGold')));
          expect(carried, isNot(contains(tv.kept.keys.secret)));
          expect(carried, isNot(contains(phone.tv.keys.secret)));
        }
      },
    );

    test('the TV token cannot be taken over by another TV', () async {
      await tv.open(now: _t0);
      expect(await site.register(tv.kept.id, 'another-token'), isFalse);
      expect(await site.take(tv.kept.id, 'another-token'), isNull);
    });

    test('a removed phone hears it and its changes are ignored', () async {
      await paired();
      final String id = tv.kept.phones.single.id;
      expect(tv.remove(id), isTrue);
      await tv.minute(_at(2));
      expect(
        (await phone.refresh(phone.tv.tvId, now: _at(3)))?.status,
        LinkedTvStatusEnum.removed,
      );
      final RemoteEnvelopeReadModel late = RemoteEnvelopeReadModel(
        phone: id,
        kind: RemoteMessageEnum.set,
        body: _Tv.cipher.sealFor(
          RemoteRules.set(50, <String, Object?>{'font': 'x'}),
          mySecret: phone.tv.keys.secret,
          theirKey: phone.tv.tvKey,
        ),
      );
      await site.send(phone.tv.tvId, late);
      expect((await tv.minute(_at(4))).patch, isEmpty);
      expect(tv.remove(id), isFalse, reason: 'already gone');
    });

    test('a phone that removes the TV is taken off the TV too', () async {
      await paired();
      final String tvId = phone.tv.tvId;
      await phone.forget(tvId);
      expect(phone.store.linked, isEmpty);
      await tv.minute(_at(2));
      expect(tv.kept.phones, isEmpty);
      expect(tv.kept.gone, isEmpty, reason: 'it left; nobody to tell');
    });

    test('nobody else can make a phone leave', () async {
      await paired();
      await site.send(
        phone.tv.tvId,
        RemoteEnvelopeReadModel(
          phone: phone.tv.phoneId,
          kind: RemoteMessageEnum.leave,
          body: _Tv.cipher.sealFor(
            RemoteRules.leave(5),
            mySecret: _Tv.cipher.newKeys().secret,
            theirKey: phone.tv.tvKey,
          ),
        ),
      );
      await tv.minute(_at(2));
      expect(tv.kept.phones.length, 1);
    });

    test('offline, a change is not kept as sent', () async {
      await paired();
      site.online = false;
      expect(
        await phone.change(phone.tv.tvId, <String, Object?>{'font': 'x'}),
        isFalse,
      );
      expect(phone.tv.seq, 0);
      expect(phone.tv.busy, isFalse);
    });

    test('a phone that is not linked yet cannot send changes', () async {
      final String link = (await tv.open(now: _t0))!;
      await phone.link(link);
      expect(
        await phone.change(phone.tv.tvId, <String, Object?>{'font': 'x'}),
        isFalse,
      );
    });
  });

  group('the TV asks the site', () {
    test('never when no phone is paired and pairing is closed', () async {
      await tv.take(now: _t0);
      expect(site.takes, 0);
      await tv.open(now: _t0);
      tv.close();
      await tv.take(now: _at(5));
      expect(site.takes, 0);
    });

    test('once a minute with phones, at once when forced', () async {
      await paired();
      final int before = site.takes;
      await tv.take(now: _at(10));
      await tv.take(now: _at(10).add(const Duration(seconds: 30)));
      expect(site.takes, before + 1);
      await tv.take(now: _at(11));
      expect(site.takes, before + 2);
      await tv.take(now: _at(11), force: true);
      expect(site.takes, before + 3);
    });

    test('every few seconds for a while after a phone spoke', () async {
      await paired();
      await phone.change(phone.tv.tvId, <String, Object?>{'font': 'x'});
      await tv.take(now: _at(10));
      const Duration hot = RemoteRules.hotCheck;
      expect(tv.take.due(_at(10).add(hot)), isTrue, reason: 'someone is here');
      final DateTime cold = _at(10).add(RemoteRules.hotFor);
      await tv.take(now: cold);
      expect(
        tv.take.due(cold.add(hot)),
        isFalse,
        reason: 'quiet again: back to once a minute',
      );
      expect(tv.take.due(cold.add(RemoteRules.checkEvery)), isTrue);
    });

    test('changes the phone screen saw wait for the board to apply', () async {
      await paired();
      await phone.change(phone.tv.tvId, <String, Object?>{'font': 'x'});
      final RemoteInboxReadModel seen = await tv.take(
        now: _at(2),
        force: true,
        apply: false,
      );
      expect(seen.patch, <String, Object?>{'font': 'x'});
      final RemoteInboxReadModel applied = await tv.take(now: _at(3));
      expect(applied.patch, <String, Object?>{'font': 'x'});
      expect((await tv.take(now: _at(4))).patch, isEmpty);
    });

    test('reports only when something changed, and once a day', () async {
      await paired();
      final int before = site.log.length;
      await tv.publish(settings: tv.settings, label: 'PENDİK', now: _at(2));
      await tv.publish(settings: tv.settings, label: 'PENDİK', now: _at(3));
      expect(site.log.length, before, reason: 'nothing new');
      await tv.publish(
        settings: <String, Object?>{...tv.settings, 'font': 'x'},
        label: 'PENDİK',
        now: _at(4),
      );
      expect(site.log.length, before + 1);
      await tv.publish(
        settings: <String, Object?>{...tv.settings, 'font': 'x'},
        label: 'PENDİK',
        now: _at(4).add(const Duration(days: 1)),
      );
      expect(site.log.length, before + 2);
    });

    test('offline: nothing breaks, it goes on next time', () async {
      await paired();
      await phone.change(phone.tv.tvId, <String, Object?>{'font': 'x'});
      site.online = false;
      expect((await tv.minute(_at(2))).patch, isEmpty);
      site.online = true;
      expect((await tv.minute(_at(3))).patch, <String, Object?>{'font': 'x'});
    });
  });

  group('on the same network', () {
    test('a change goes straight to the TV, without the site', () async {
      site.lan.up = true;
      await paired();
      await tv.minute(_at(2));
      await phone.refresh(phone.tv.tvId, now: _at(2));
      expect(phone.tv.lan, FakeLan.at, reason: 'the TV told where it listens');
      site.online = false;
      final DateTime now = _at(3);
      expect(
        await phone.change(phone.tv.tvId, <String, Object?>{'colors': 'x'}),
        isTrue,
      );
      expect(site.lan.sent, 1);
      expect(tv.take.due(now), isTrue, reason: 'read at the next second');
      expect((await tv.take(now: now)).patch, <String, Object?>{'colors': 'x'});
    });

    test('off that network the site carries it', () async {
      site.lan.up = true;
      await paired();
      await tv.minute(_at(2));
      await phone.refresh(phone.tv.tvId, now: _at(2));
      site.lan.up = false;
      expect(
        await phone.change(phone.tv.tvId, <String, Object?>{'colors': 'x'}),
        isTrue,
      );
      expect(site.lan.sent, 0);
      expect((await tv.take(now: _at(4), force: true)).patch, <String, Object?>{
        'colors': 'x',
      });
    });

    test('a stranger on the network cannot change anything', () async {
      site.lan.up = true;
      await paired();
      await tv.minute(_at(2));
      final RemoteEnvelopeReadModel forged = RemoteEnvelopeReadModel(
        phone: phone.tv.phoneId,
        kind: RemoteMessageEnum.set,
        body: _Tv.cipher.sealFor(
          RemoteRules.set(99, <String, Object?>{'colors': 'x'}),
          mySecret: _Tv.cipher.newKeys().secret,
          theirKey: tv.kept.keys.key,
        ),
      );
      expect(await site.lan.send(FakeLan.at, forged), isTrue);
      expect((await tv.take(now: _at(3))).patch, isEmpty);
    });
  });
}
