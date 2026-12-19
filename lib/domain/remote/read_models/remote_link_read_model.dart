import 'package:prayer_times_tv/core/base/base_read_model.dart';

/// What a TV's QR gives a phone: the TV's [tvId] at the site, its public
/// [tvKey], and the [pairKey] that seals a request to be paired.
final class RemoteLinkReadModel extends BaseReadModel {
  const RemoteLinkReadModel({
    required this.tvId,
    required this.tvKey,
    required this.pairKey,
  });

  final String tvId;
  final String tvKey;
  final String pairKey;

  @override
  List<Object?> get props => <Object?>[tvId, tvKey, pairKey];
}
