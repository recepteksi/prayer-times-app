// Event beacon for the download page (/), the web app (/app) and the Android app.
//   Page:  navigator.sendBeacon('/api/t', JSON.stringify({e:'view', path, ref}))
//   Apps:  GET /api/t?e=ping&install=<random id>&v=<version>&place=<id name>&design=…&colors=…&platform=…
// Stores one line per event (api/_log.js). Always answers 204 quickly.
const { logEvent, clip } = require('./_log');

const EVENTS = new Set(['view', 'click', 'app_open', 'ping']);
const FIELDS = ['path', 'ref', 'target', 'install', 'v', 'place', 'design', 'colors', 'font', 'platform', 'lang', 'screen',
  // From a TV that updates itself, never from a Google Play copy: why its screen went dark.
  'model', 'sleep', 'off'];

module.exports = async function handler(req, res) {
  let data = req.query || {};
  if (req.method === 'POST') {
    try {
      data = typeof req.body === 'string' ? JSON.parse(req.body) : req.body || {};
    } catch (_) {
      data = {};
    }
  }
  const e = clip(data.e, 20);
  if (EVENTS.has(e)) {
    const fields = { e };
    for (const k of FIELDS) {
      const v = clip(data[k] == null ? undefined : String(data[k]), 200);
      if (v) fields[k] = v;
    }
    await logEvent(req, fields);
  }
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.status(204).end();
};
