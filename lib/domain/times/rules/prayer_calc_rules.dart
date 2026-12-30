import 'dart:math' as math;

/// Astronomical prayer-time calculation (Diyanet-style parameters).
///
/// Used only for days no Diyanet table covers. [offsetsMinutes] is added to
/// imsak, sunrise, dhuhr, asr, maghrib and isha; the values in
/// [istanbul] were fitted against Diyanet's official 2026 Istanbul table
/// (tool/calibrate.dart); [at] is the same method elsewhere. [rawMinutes] are unrounded minutes after local
/// midnight (the noon estimate is iterated once for precision); [minutes]
/// rounds them.
final class PrayerCalcRules {
  const PrayerCalcRules({
    required this.latitude,
    required this.longitude,
    this.utcOffsetHours = 3,
    this.fajrAngle = 18,
    this.ishaAngle = 17,
    this.offsetsMinutes = const [0, 0, 0, 0, 0, 0],
  });

  final double latitude;
  final double longitude;
  final double utcOffsetHours;
  final double fajrAngle;
  final double ishaAngle;

  final List<double> offsetsMinutes;

  static const PrayerCalcRules istanbul = PrayerCalcRules(
    latitude: 41.0082,
    longitude: 28.9784,
    offsetsMinutes: <double>[0, -7, 5, 4, 7, 0],
  );

  PrayerCalcRules at(double latitude, double longitude) => PrayerCalcRules(
    latitude: latitude,
    longitude: longitude,
    offsetsMinutes: offsetsMinutes,
  );

  List<double> rawMinutes(DateTime date) {
    final jd = _julianDay(date.year, date.month, date.day) - longitude / 360;
    final noon = _sun(jd + 0.5);
    final dhuhr = 12 + utcOffsetHours - longitude / 15 - noon.eqt;

    double timeForAngle(double angle, double approx, {bool ccw = false}) {
      final s = _sun(jd + approx / 24);
      final t =
          _acosD(
            (-_sinD(angle) - _sinD(s.decl) * _sinD(latitude)) /
                (_cosD(s.decl) * _cosD(latitude)),
          ) /
          15;
      final d = 12 + utcOffsetHours - longitude / 15 - s.eqt;
      return ccw ? d - t : d + t;
    }

    double asrTime(double approx) {
      final s = _sun(jd + approx / 24);
      final angle = -_acotD(1 + _tanD((latitude - s.decl).abs()));
      final t =
          _acosD(
            (-_sinD(angle) - _sinD(s.decl) * _sinD(latitude)) /
                (_cosD(s.decl) * _cosD(latitude)),
          ) /
          15;
      return 12 + utcOffsetHours - longitude / 15 - s.eqt + t;
    }

    final hours = [
      timeForAngle(fajrAngle, 5, ccw: true),
      timeForAngle(0.833, 6, ccw: true),
      dhuhr,
      asrTime(15),
      timeForAngle(0.833, 18),
      timeForAngle(ishaAngle, 19),
    ];
    return [for (var i = 0; i < 6; i++) hours[i] * 60 + offsetsMinutes[i]];
  }

  List<int> minutes(DateTime date) =>
      rawMinutes(date).map((m) => m.round()).toList();

  static double _julianDay(int y, int m, int d) {
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        d +
        b -
        1524.5;
  }

  static ({double decl, double eqt}) _sun(double jd) {
    final d = jd - 2451545.0;
    final g = _fix(357.529 + 0.98560028 * d, 360);
    final q = _fix(280.459 + 0.98564736 * d, 360);
    final l = _fix(q + 1.915 * _sinD(g) + 0.020 * _sinD(2 * g), 360);
    final e = 23.439 - 0.00000036 * d;
    final ra = _fix(_atan2D(_cosD(e) * _sinD(l), _cosD(l)) / 15, 24);
    final decl = _asinD(_sinD(e) * _sinD(l));
    final eqt = q / 15 - ra;
    return (
      decl: decl,
      eqt: eqt > 12 ? eqt - 24 : (eqt < -12 ? eqt + 24 : eqt),
    );
  }

  static double _fix(double a, double b) {
    final r = a - b * (a / b).floor();
    return r < 0 ? r + b : r;
  }

  static const _d2r = math.pi / 180;
  static double _sinD(double d) => math.sin(d * _d2r);
  static double _cosD(double d) => math.cos(d * _d2r);
  static double _tanD(double d) => math.tan(d * _d2r);
  static double _asinD(double x) => math.asin(x) / _d2r;
  static double _acosD(double x) => math.acos(x.clamp(-1.0, 1.0)) / _d2r;
  static double _atan2D(double y, double x) => math.atan2(y, x) / _d2r;
  static double _acotD(double x) => math.atan(1 / x) / _d2r;
}
