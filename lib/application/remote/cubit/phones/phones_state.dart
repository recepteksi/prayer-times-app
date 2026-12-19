part of 'phones_cubit.dart';

/// What the TV's phone screen shows. It has one thing to show,
/// [PhonesShownState].
sealed class PhonesState extends Equatable {
  const PhonesState();
}

/// The pairing [link] for the QR (null while it is made, or when the TV is
/// offline: [offline]), until when it works ([until]; [expired] once past),
/// the phones [waiting] for the owner and the [phones] paired.
final class PhonesShownState extends PhonesState {
  const PhonesShownState({
    this.link,
    this.until,
    this.offline = false,
    this.expired = false,
    this.waiting = const <RemotePhoneReadModel>[],
    this.phones = const <RemotePhoneReadModel>[],
  });

  final String? link;
  final DateTime? until;
  final bool offline;
  final bool expired;
  final List<RemotePhoneReadModel> waiting;
  final List<RemotePhoneReadModel> phones;

  @override
  List<Object?> get props => <Object?>[
    link,
    until,
    offline,
    expired,
    waiting,
    phones,
  ];
}
