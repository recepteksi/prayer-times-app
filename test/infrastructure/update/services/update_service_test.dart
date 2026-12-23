import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/times/enums/fajr_rule_enum.dart';
import 'package:prayer_times_tv/domain/update/enums/app_store_enum.dart';
import 'package:prayer_times_tv/domain/update/enums/update_result_enum.dart';
import 'package:prayer_times_tv/domain/update/read_models/update_check_read_model.dart';
import 'package:prayer_times_tv/infrastructure/update/services/app_store_lookup_service.dart';
import 'package:prayer_times_tv/infrastructure/update/services/update_service.dart';

import '../../device/services/fake_device.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<UpdateCheckReadModel> checkWith(Map<String, String>? answer) {
    fakeDevice((MethodCall c) async => answer);
    return UpdateService(const AppStoreLookupService()).check(force: false);
  }

  test('every answer of the updater, with the morning rule', () async {
    for (final (String said, UpdateResultEnum means)
        in <(String, UpdateResultEnum)>[
          ('none', UpdateResultEnum.none),
          ('installing', UpdateResultEnum.installing),
          ('needsPermission', UpdateResultEnum.needsPermission),
          ('blocked', UpdateResultEnum.blocked),
          ('inStore', UpdateResultEnum.inStore),
          ('error', UpdateResultEnum.error),
          ('?', UpdateResultEnum.error),
        ]) {
      final UpdateCheckReadModel r = await checkWith(<String, String>{
        'result': said,
        'version': '2.0',
        'why': 'x',
        'manifest': '{"fajrRule": "${FajrRuleEnum.values.last.name}"}',
      });
      expect((r.result, r.version, r.why), (means, '2.0', 'x'));
      expect(
        r.fajrRule,
        FajrRuleEnum.fromRemote(FajrRuleEnum.values.last.name),
      );
      expect(
        r.store,
        said == 'inStore' ? AppStoreEnum.play : AppStoreEnum.none,
      );
    }
  });

  test('a rule that is no text, or no answer, breaks nothing', () async {
    final UpdateCheckReadModel r = await checkWith(<String, String>{
      'result': 'none',
      'manifest': '{"fajrRule": 5}',
    });
    expect((r.result, r.fajrRule), (UpdateResultEnum.none, null));
    expect((await checkWith(null)).result, UpdateResultEnum.error);
  });
}
