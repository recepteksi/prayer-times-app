// Each TV's announcement, for phones to edit (page: /duyuru?c=<code>). Kept in Upstash Redis
// beside the usage log (see _log.js):
//   ann:<code>   hash {text, rev, at}; rev counts every save (phone or TV); kept a year after the last
//   annw:<code>  saves in the current minute (at most WRITES_PER_MINUTE)
// GET ?c=<code> → {text, rev} (rev 0 = never saved); POST {c, text} → {text, rev}.
// The code is the only key: 10 characters of a 31-letter alphabet made on the TV
// (AnnouncementRules in the app), so it cannot be guessed; a new one on the TV shuts old phones out.
// The text is held to the app's limits (AnnouncementRules.maxLength / maxLines).
const { redis, enabled } = require('./_log');

const CODE = /^[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{10}$/;
const MAX_LENGTH = 400;
const MAX_LINES = 8;
const KEEP = 365 * 24 * 3600;
const WRITES_PER_MINUTE = 20;

function clean(text) {
  const lines = text.replace(/\r\n?/g, '\n').split('\n').slice(0, MAX_LINES).join('\n').trim();
  return lines.length > MAX_LENGTH ? lines.slice(0, MAX_LENGTH).trim() : lines;
}

function body(req) {
  if (typeof req.body === 'string') {
    try { return JSON.parse(req.body); } catch { return {}; }
  }
  return req.body || {};
}

module.exports = async function handler(req, res) {
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('X-Robots-Tag', 'noindex, nofollow');
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
  if (req.method === 'OPTIONS') return res.status(204).end();
  if (req.method !== 'GET' && req.method !== 'POST') return res.status(405).json({ error: 'GET or POST' });
  const b = req.method === 'POST' ? body(req) : {};
  const code = String((req.method === 'POST' ? b.c : req.query.c) || '').toUpperCase().replace(/[\s-]/g, '');
  if (!CODE.test(code)) return res.status(400).json({ error: 'bad code' });
  if (!enabled()) return res.status(503).json({ error: 'storage not connected' });
  const key = `ann:${code}`;
  try {
    if (req.method === 'GET') {
      const [flat] = await redis([['HGETALL', key]]);
      const h = {};
      for (let i = 0; i + 1 < (flat || []).length; i += 2) h[flat[i]] = flat[i + 1];
      return res.status(200).json({ text: h.text || '', rev: Number(h.rev || 0) });
    }
    if (typeof b.text !== 'string') return res.status(400).json({ error: 'text missing' });
    const text = clean(b.text);
    const [writes] = await redis([['INCR', `annw:${code}`], ['EXPIRE', `annw:${code}`, 60, 'NX']]);
    if (writes > WRITES_PER_MINUTE) return res.status(429).json({ error: 'too many saves; wait a minute' });
    const [rev] = await redis([
      ['HINCRBY', key, 'rev', 1],
      ['HSET', key, 'text', text, 'at', new Date().toISOString()],
      ['EXPIRE', key, KEEP],
    ]);
    return res.status(200).json({ text, rev });
  } catch (e) {
    return res.status(503).json({ error: 'storage not reachable; try again' });
  }
};
