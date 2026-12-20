/// How adding a TV on a phone went: the request was [sent] (the owner accepts
/// it on the TV), the text was [badLink] (not a TV's pairing code), the site
/// could not be reached ([offline]; nothing was kept), or the phone's camera
/// could not be opened to read the TV's code ([noCamera]).
enum LinkResultEnum { sent, badLink, offline, noCamera }
