import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/remote/enums/remote_message_enum.dart';

/// One message as the site carries it: which [phone] sent it, its [kind], and
/// the sealed [body] the site cannot read.
final class RemoteEnvelopeReadModel extends BaseReadModel {
  const RemoteEnvelopeReadModel({
    required this.phone,
    required this.kind,
    required this.body,
  });

  final String phone;
  final RemoteMessageEnum kind;
  final String body;

  @override
  List<Object?> get props => <Object?>[phone, kind, body];
}
