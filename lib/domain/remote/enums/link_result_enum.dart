/// How adding a TV on a phone went: the request was [sent] (the owner accepts
/// it on the TV), the text was [badLink] (not a TV's pairing link), or the
/// site could not be reached ([offline]; nothing was kept).
enum LinkResultEnum { sent, badLink, offline }
