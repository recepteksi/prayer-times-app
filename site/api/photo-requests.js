// Background photos sent in by users (page: /send-photo), waiting for the owner's approval in
// the photo panel (/photos?key=<LOG_KEY>, "Requests"). Nothing here is shown to users: an approved
// photo goes through the panel's own add + publish, then its request is deleted.
//
// Kept in Upstash Redis beside the photos (see _photos.js), each for KEEP seconds:
//   bgreq:list           ids waiting, newest first
//   bgreq:<id>           {id, name, uploader, category, at} (JSON)
//   bgreq:file:<id>-l    the photo as sent (JPEG, base64; the browser made it at most 2560 px long)
//   bgreq:file:<id>-s    its preview (480 px wide)
//   bgreq:ip:<hash>      requests from one address today (no raw IP is kept)
//
// POST {action: "send", name, uploader, category, consent, photo, preview}  anyone; → {ok}
// Errors are {error: <code>} in English (photo_size, daily_limit, …); the page shows its own words.
// GET  (X-Panel-Key)                                                       → {requests}
// GET  ?key=<LOG_KEY>&file=<id>&size=l|s                                    → the JPEG (img src)
// POST {action: "delete", id} (X-Panel-Key)                                → {requests}
const crypto = require('crypto');
const keyOk = require('./_key');
const { redis, enabled } = require('./_log');

const CATEGORIES = ['haram', 'mosque', 'interior', 'nature', 'other'];
const MAX_PHOTO = 2.4e6; // bytes of the JPEG (base64 makes ~3.2 MB; Vercel takes 4.5 MB a request)
const MAX_PREVIEW = 2e5;
const MAX_WAITING = 40; // about 100 MB of the store's free 256 MB
const PER_DAY = 5; // requests from one address a day
const KEEP = 60 * 24 * 3600;
const ID = /^[a-z0-9]{12}$/;

class Refused extends Error {}
const need = (ok, message) => { if (!ok) throw new Refused(message); };
const text = (v, n) => (typeof v === 'string' ? v.trim().replace(/\s+/g, ' ').slice(0, n) : '');

function jpeg(data, max) {
  need(typeof data === 'string', 'photo_missing');
  const bytes = Buffer.from(data, 'base64');
  need(bytes.length > 1000 && bytes.length <= max, 'photo_size');
  need(bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff, 'photo_not_jpeg');
  return bytes.toString('base64');
}

async function list() {
  const [ids] = await redis([['LRANGE', 'bgreq:list', 0, MAX_WAITING]]);
  if (!ids.length) return [];
  const metas = await redis(ids.map((id) => ['GET', `bgreq:${id}`]));
  const gone = ids.filter((_, i) => !metas[i]); // expired after KEEP: drop from the list
  if (gone.length) await redis(gone.map((id) => ['LREM', 'bgreq:list', 0, id]));
  return metas.filter(Boolean).map((m) => JSON.parse(m));
}

async function send(req, a) {
  const name = text(a.name, 80);
  const uploader = text(a.uploader, 80);
  need(name && uploader, 'name_required');
  need(CATEGORIES.includes(a.category), 'category_required');
  need(a.consent === true, 'consent_required');
  const photo = jpeg(a.photo, MAX_PHOTO);
  const preview = jpeg(a.preview, MAX_PREVIEW);
  const ip = String(req.headers['x-forwarded-for'] || '').split(',')[0].trim();
  const who = crypto.createHmac('sha256', process.env.LOG_KEY || 'requests').update(ip).digest('hex').slice(0, 16);
  const day = `bgreq:ip:${who}:${new Date().toISOString().slice(0, 10)}`;
  const [count, , waiting] = await redis([['INCR', day], ['EXPIRE', day, 86400], ['LLEN', 'bgreq:list']]);
  need(count <= PER_DAY, 'daily_limit');
  need(waiting < MAX_WAITING, 'queue_full');
  const id = crypto.randomBytes(9).toString('base64url').toLowerCase().replace(/[^a-z0-9]/g, '0').slice(0, 12);
  const meta = { id, name, uploader, category: a.category, at: new Date().toISOString() };
  await redis([
    ['SET', `bgreq:file:${id}-l`, photo, 'EX', KEEP],
    ['SET', `bgreq:file:${id}-s`, preview, 'EX', KEEP],
    ['SET', `bgreq:${id}`, JSON.stringify(meta), 'EX', KEEP],
    ['LPUSH', 'bgreq:list', id],
  ], 20000);
}

async function remove(id) {
  need(typeof id === 'string' && ID.test(id), 'no such request');
  await redis([
    ['LREM', 'bgreq:list', 0, id],
    ['DEL', `bgreq:${id}`, `bgreq:file:${id}-l`, `bgreq:file:${id}-s`],
  ]);
}

module.exports = async function handler(req, res) {
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('X-Robots-Tag', 'noindex, nofollow');
  if (!enabled()) return res.status(503).json({ error: 'storage_off' });
  const a = (req.method === 'POST' && req.body) || {};
  try {
    if (req.method === 'POST' && a.action === 'send') {
      await send(req, a);
      return res.status(200).json({ ok: true });
    }
    const panel = keyOk(req.headers['x-panel-key']) || keyOk(req.query.key);
    if (!panel) return res.status(404).json({ error: 'Not found' });
    if (req.method === 'GET' && req.query.file) {
      const id = String(req.query.file);
      need(ID.test(id) && ['l', 's'].includes(req.query.size), 'bad file');
      const [data] = await redis([['GET', `bgreq:file:${id}-${req.query.size}`]], 20000);
      if (!data) return res.status(404).json({ error: 'gone' });
      res.setHeader('Content-Type', 'image/jpeg');
      res.setHeader('X-Content-Type-Options', 'nosniff');
      return res.status(200).send(Buffer.from(data, 'base64'));
    }
    if (req.method === 'POST' && a.action === 'delete') await remove(a.id);
    else need(req.method === 'GET', 'unknown action');
    return res.status(200).json({ requests: await list() });
  } catch (e) {
    return e instanceof Refused
      ? res.status(400).json({ error: e.message })
      : res.status(503).json({ error: 'storage_unreachable' });
  }
};
