/// What the repeater loops: nothing ([off], the reading stops at its end),
/// each [ayah] (with a count: each ayah that many times, then the next), a
/// [range] of ayahs, or [all] of the reading (the board's default: it starts
/// again when the reading ends, as before 1.18).
enum RepeatModeEnum { off, ayah, range, all }
