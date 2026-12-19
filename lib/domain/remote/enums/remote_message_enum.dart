/// What a phone sends a TV through the site: [join] asks to be paired (sealed
/// with the pairing key from the TV's QR), [set] changes settings and
/// [leave] takes the phone off the TV (both sealed between the phone's and the
/// TV's own keys).
enum RemoteMessageEnum { join, set, leave }
