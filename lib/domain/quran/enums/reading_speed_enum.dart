/// How fast the recitation plays, as a [factor] of the recording: [half] and
/// [slow] for following closely or learning, [normal] as recorded, [brisk],
/// [fast] and [twice] for revision. The highlighted word follows the sound
/// at every speed.
enum ReadingSpeedEnum {
  half(0.5),
  slow(0.75),
  normal(1),
  brisk(1.25),
  fast(1.5),
  twice(2);

  const ReadingSpeedEnum(this.factor);

  final double factor;
}
