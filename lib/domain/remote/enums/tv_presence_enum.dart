/// Whether a TV answers now, as a phone knows it: [online] (its board asked the
/// site for messages a moment ago), [offline] (it did not: off, asleep,
/// another app in front, or no internet), [unknown] (the phone could not ask,
/// or asked too long ago).
enum TvPresenceEnum { online, offline, unknown }
