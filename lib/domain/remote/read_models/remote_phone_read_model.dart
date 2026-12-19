import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';

/// A phone as its TV knows it: the [id] it writes under at the site, its
/// public [key], the short [code] both screens show, the last change number
/// [seq] the TV took from it (an older or repeated one is ignored), and when
/// it asked to be paired ([since]).
final class RemotePhoneReadModel extends BaseReadModel {
  const RemotePhoneReadModel({
    required this.id,
    required this.key,
    required this.code,
    required this.since,
    this.seq = ValueConstants.zero,
  });

  final String id;
  final String key;
  final String code;
  final DateTime since;
  final int seq;

  RemotePhoneReadModel withSeq(int next) => RemotePhoneReadModel(
    id: id,
    key: key,
    code: code,
    since: since,
    seq: next,
  );

  @override
  List<Object?> get props => <Object?>[id, key, code, since, seq];
}
