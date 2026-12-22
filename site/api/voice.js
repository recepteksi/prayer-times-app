// Voice files for the web version (/app). The recitations live on the owner's Google
// Drive (public), but Drive sends browsers no CORS header, so a page can't read them.
// This returns one 4 MB part of an allowed file (Vercel caps a response at 4.5 MB);
// the app joins the parts and plays the whole surah from memory (exact seeking).
//   /api/voice?id=<drive file id>&part=<0-based>
// Only the voice files listed in _voice_ids.json (written by tool/quran/build_audio.py).
// Parts never change: cached at Vercel's CDN, so Drive sees each part about once. Drive answers
// a part with 206; a 200 is a page of its own ("too many downloads"), which must not be cached.
const IDS = new Set(require('./_voice_ids.json'));
const PART = 4000000;

module.exports = async function handler(req, res) {
  const id = typeof req.query.id === 'string' ? req.query.id : '';
  const part = Number.parseInt(req.query.part, 10);
  if (!IDS.has(id) || !(part >= 0 && part < 64)) {
    res.status(400).setHeader('Cache-Control', 'no-store').send('bad request');
    return;
  }
  try {
    const from = part * PART;
    const r = await fetch(`https://drive.usercontent.google.com/download?id=${id}&export=download&confirm=t`, {
      headers: { Range: `bytes=${from}-${from + PART - 1}` },
      redirect: 'follow',
      signal: AbortSignal.timeout(25000),
    });
    if (r.status !== 206) {
      res.status(502).setHeader('Cache-Control', 'no-store').send('upstream ' + r.status);
      return;
    }
    const body = Buffer.from(await r.arrayBuffer());
    res.setHeader('Cache-Control', 'public, s-maxage=31536000, max-age=86400, immutable');
    res.setHeader('Content-Type', 'application/octet-stream');
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.status(200).send(body);
  } catch (e) {
    res.status(504).setHeader('Cache-Control', 'no-store').send('upstream failed');
  }
};
