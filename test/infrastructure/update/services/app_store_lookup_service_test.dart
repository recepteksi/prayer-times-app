import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/infrastructure/update/services/app_store_lookup_service.dart';

void main() {
  test('parse reads the version and the App Store page', () {
    expect(
      AppStoreLookupService.parse(
        '{"resultCount":1,"results":[{"trackId":1,"version":"1.9.4",'
        '"trackViewUrl":"https://apps.apple.com/tr/app/id1"}]}',
      ),
      (version: '1.9.4', url: 'https://apps.apple.com/tr/app/id1'),
    );
  });

  test('parse is null when the app is not in that store', () {
    expect(
      AppStoreLookupService.parse('{"resultCount":0,"results":[]}'),
      isNull,
    );
    expect(AppStoreLookupService.parse('[]'), isNull);
    expect(
      AppStoreLookupService.parse('{"results":[{"version":"1.0"}]}'),
      isNull,
    );
  });
}
