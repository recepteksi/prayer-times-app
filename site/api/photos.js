// The photo panel's API (page: /photos?key=<LOG_KEY>). POST {action, …} with the key in the
// X-Panel-Key header; every answer is the panel's state. Edits change the draft list, "publish"
// makes it the live one. The browser makes the three JPEGs, sent one by one ("file") before "add".
const keyOk = require('./_key');
const { redis, enabled, lists, first, fileKey, SIZES, ID } = require('./_photos');

// The app's BackgroundCategoryEnum; anything else shows under "other".
const CATEGORIES = ['haram', 'mosque', 'interior', 'nature', 'other'];
const MAX_FILE = 3e6; // bytes of one JPEG (Vercel takes 4.5 MB per request)
const MAX_ADDED = 100; // about 150 MB of the store's free 256 MB

class Refused extends Error {}
const need = (ok, message) => { if (!ok) throw new Refused(message); };
const text = (v) => (typeof v === 'string' ? v.trim().slice(0, 120) : '');

function details(a) {
  const tr = text(a.tr), en = text(a.en), credit = text(a.credit);
  need(tr && en && credit, 'names and credit are required');
  need(CATEGORIES.includes(a.category), 'unknown category');
  return { category: a.category, name: { tr, en }, credit };
}

/// Puts entry after the last photo of its category (or at the end).
function insert(images, entry) {
  const last = images.map((im) => im.category).lastIndexOf(entry.category);
  images.splice(last < 0 ? images.length : last + 1, 0, entry);
}

async function newId(id) {
  need(typeof id === 'string' && id.length <= 60 && ID.test(id), 'id: lowercase letters, digits and dashes only');
  const [used, count] = await redis([['SISMEMBER', 'bg:used', id], ['SCARD', 'bg:used']]);
  need(!used && !first.images.some((im) => im.id === id), `"${id}" is taken; pick another id`);
  need(count < MAX_ADDED, `the photo store is full (${MAX_ADDED} added photos)`);
}

async function run(a) {
  if (a.action === 'restore') {
    // The first list's own files, put back from the repository's history after they left the
    // deploy (1.19.0). Only those ids, only JPEGs, kept for good, never over a file already there.
    need(first.images.some((im) => im.id === a.id), 'not a photo of the first list');
    need(SIZES.includes(a.size) && typeof a.data === 'string', 'bad file');
    const jpeg = Buffer.from(a.data, 'base64');
    need(jpeg.length <= MAX_FILE, 'photo file too large');
    need(jpeg[0] === 0xff && jpeg[1] === 0xd8 && jpeg[2] === 0xff, 'not a JPEG');
    await redis([['SET', fileKey(a.id, a.size), jpeg.toString('base64'), 'NX']], 20000);
    return;
  }
  if (a.action === 'file') {
    await newId(a.id);
    need(SIZES.includes(a.size) && typeof a.data === 'string', 'bad file');
    const jpeg = Buffer.from(a.data, 'base64');
    need(jpeg.length <= MAX_FILE, 'photo file too large');
    need(jpeg[0] === 0xff && jpeg[1] === 0xd8 && jpeg[2] === 0xff, 'not a JPEG');
    // An upload that is never finished with "add" goes away after an hour.
    await redis([['SET', fileKey(a.id, a.size), jpeg.toString('base64'), 'EX', 3600]], 20000);
    return;
  }
  const { live, draft } = await lists();
  const images = draft.images;
  const saved = () => ['SET', 'bg:draft', JSON.stringify(draft)];
  if (a.action === 'publish') {
    need(images.length, 'the list is empty');
    await redis([['SET', 'bg:live', JSON.stringify(draft)]]);
    return;
  }
  if (a.action === 'add') {
    const entry = details(a);
    await newId(a.id);
    const keys = SIZES.map((s) => fileKey(a.id, s));
    const [there] = await redis([['EXISTS', ...keys]]);
    need(there === SIZES.length, 'the photo did not arrive; try again');
    insert(images, {
      id: a.id, ...entry,
      preview: `${a.id}-s.jpg`, landscape: `${a.id}-l.jpg`, portrait: `${a.id}-p.jpg`,
    });
    await redis([...keys.map((k) => ['PERSIST', k]), ['SADD', 'bg:used', a.id], saved()]);
    return;
  }
  const at = images.findIndex((im) => im.id === a.id);
  need(at >= 0, 'no such photo');
  const im = images[at];
  const after = [];
  if (a.action === 'update') {
    const was = im.category;
    Object.assign(im, details(a));
    if (im.category !== was) {
      images.splice(at, 1);
      insert(images, im);
    }
  } else if (a.action === 'move') {
    const same = images.flatMap((x, i) => (x.category === im.category ? [i] : []));
    const to = same[same.indexOf(at) + (a.dir > 0 ? 1 : -1)];
    if (to !== undefined) [images[at], images[to]] = [images[to], images[at]];
  } else if (a.action === 'remove') {
    images.splice(at, 1);
    // A published file never goes away: devices may use it.
    if (!live.images.some((x) => x.id === im.id)) {
      after.push(['DEL', ...SIZES.map((s) => fileKey(im.id, s))]);
    }
  } else {
    need(false, 'unknown action');
  }
  await redis([saved(), ...after]);
}

module.exports = async function handler(req, res) {
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('X-Robots-Tag', 'noindex, nofollow');
  if (!keyOk(req.headers['x-panel-key'])) return res.status(404).json({ error: 'Not found' });
  if (!enabled()) return res.status(503).json({ error: 'photo storage not connected' });
  try {
    if (req.method === 'POST') await run(req.body || {});
    if (req.method === 'POST' && ['file', 'restore'].includes(req.body.action)) {
      return res.status(200).json({ ok: true });
    }
    const { live, draft } = await lists();
    return res.status(200).json({
      images: draft.images,
      categories: CATEGORIES,
      live: live.images.map((im) => im.id),
      published: JSON.stringify(live) === JSON.stringify(draft),
    });
  } catch (e) {
    return e instanceof Refused
      ? res.status(400).json({ error: e.message })
      : res.status(503).json({ error: 'photo storage not reachable; try again' });
  }
};
