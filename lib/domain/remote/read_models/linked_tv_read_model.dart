import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_keys_read_model.dart';

/// A TV as a paired phone knows it: the TV's [tvId] and public [tvKey], this
/// phone's [phoneId] and [keys] for it, the [code] the TV shows for this
/// phone, its [status], the last change number sent ([seq]) and the last one
/// the TV reported done ([applied]), the TV's [settings] as it last reported
/// them (`settings.json`'s shape) with its place as [label] and where it
/// listens on the local network ([lan], empty: not known), the changes sent
/// and not yet reported done ([pending]), and when the phone last heard from
/// it ([checkedAt]). [name]: what the owner calls this TV on this phone
/// (owner 2026-12-20: to tell TVs apart; empty: none), [title] the name or
/// else the place. [busy]: a change has not reached the screen yet; [shown]
/// is what the screen will show once it has.
final class LinkedTvReadModel extends BaseReadModel {
  const LinkedTvReadModel({
    required this.tvId,
    required this.tvKey,
    required this.phoneId,
    required this.keys,
    required this.code,
    this.status = LinkedTvStatusEnum.waiting,
    this.seq = ValueConstants.zero,
    this.applied = ValueConstants.zero,
    this.settings = const <String, Object?>{},
    this.pending = const <String, Object?>{},
    this.label = CharConstants.empty,
    this.lan = CharConstants.empty,
    this.name = CharConstants.empty,
    this.checkedAt,
  });

  final String tvId;
  final String tvKey;
  final String phoneId;
  final RemoteKeysReadModel keys;
  final String code;
  final LinkedTvStatusEnum status;
  final int seq;
  final int applied;
  final Map<String, Object?> settings;
  final Map<String, Object?> pending;
  final String label;
  final String lan;
  final String name;
  final DateTime? checkedAt;

  bool get busy => seq > applied;

  String get title => name.isEmpty ? label : name;

  Map<String, Object?> get shown => <String, Object?>{
    ...settings,
    if (busy) ...pending,
  };

  LinkedTvReadModel copyWith({
    LinkedTvStatusEnum? status,
    int? seq,
    int? applied,
    Map<String, Object?>? settings,
    Map<String, Object?>? pending,
    String? label,
    String? lan,
    String? name,
    DateTime? checkedAt,
  }) => LinkedTvReadModel(
    tvId: tvId,
    tvKey: tvKey,
    phoneId: phoneId,
    keys: keys,
    code: code,
    status: status ?? this.status,
    seq: seq ?? this.seq,
    applied: applied ?? this.applied,
    settings: settings ?? this.settings,
    pending: pending ?? this.pending,
    label: label ?? this.label,
    lan: lan ?? this.lan,
    name: name ?? this.name,
    checkedAt: checkedAt ?? this.checkedAt,
  );

  @override
  List<Object?> get props => <Object?>[
    tvId,
    tvKey,
    phoneId,
    keys,
    code,
    status,
    seq,
    applied,
    settings,
    pending,
    label,
    lan,
    name,
    checkedAt,
  ];
}
