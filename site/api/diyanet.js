// Proxy for the web version (/app): browsers can't read namazvakitleri.diyanet.gov.tr
// directly (no CORS headers). Only the two requests the app makes are allowed:
//   /tr-TR/home/GetRegList?...  (province / district lists)
//   /tr-TR/<placeId>            (yearly table page)
// Responses are cached at Vercel's CDN, so Diyanet sees very few requests.
const HOST = 'https://namazvakitleri.diyanet.gov.tr';
const ALLOWED = [/^\/tr-TR\/home\/GetRegList\?[A-Za-z0-9=&\-]+$/, /^\/tr-TR\/\d{4,6}$/];

module.exports = async function handler(req, res) {
  const p = typeof req.query.p === 'string' ? req.query.p : '';
  if (!ALLOWED.some((r) => r.test(p))) {
    res.status(400).send('bad path');
    return;
  }
  try {
    const r = await fetch(HOST + p, {
      headers: { 'User-Agent': 'Mozilla/5.0 (Linux; Android TV) PrayerTimesTV' },
      redirect: 'follow',
      signal: AbortSignal.timeout(25000),
    });
    const body = await r.text();
    if (r.status !== 200) {
      res.status(502).setHeader('Cache-Control', 'no-store').send('upstream ' + r.status);
      return;
    }
    // Tables change once a year, lists almost never: one day fresh, a week stale-while-revalidate.
    res.setHeader('Cache-Control', 'public, s-maxage=86400, stale-while-revalidate=604800, max-age=3600');
    res.setHeader('Content-Type', r.headers.get('content-type') || 'text/plain; charset=utf-8');
    res.status(200).send(body);
  } catch (e) {
    res.status(504).setHeader('Cache-Control', 'no-store').send('upstream failed');
  }
}
