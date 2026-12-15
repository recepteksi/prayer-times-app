// Shared event log for the site and the apps, kept in Upstash Redis (REST API, no npm deps).
// Env (set by the Upstash integration in the Vercel dashboard): KV_REST_API_URL + KV_REST_API_TOKEN,
// or UPSTASH_REDIS_REST_URL + UPSTASH_REDIS_REST_TOKEN. Without them logging is a silent no-op.
//
// Privacy: no cookies, no raw IP addresses. A visitor id = short hash of IP + browser + secret,
// enough to tell "same visitor again" apart from "new visitor", not to find a person.
const crypto = require('crypto');

const URL_ = process.env.KV_REST_API_URL || process.env.UPSTASH_REDIS_REST_URL || '';
const TOKEN = process.env.KV_REST_API_TOKEN || process.env.UPSTASH_REDIS_REST_TOKEN || '';
const KEEP = 100000; // newest events kept in the list
const enabled = () => Boolean(URL_ && TOKEN);

async function redis(commands, timeout = 5000) {
  const r = await fetch(URL_ + '/pipeline', {
    method: 'POST',
    headers: { Authorization: 'Bearer ' + TOKEN, 'Content-Type': 'application/json' },
    body: JSON.stringify(commands),
    signal: AbortSignal.timeout(timeout),
  });
  if (!r.ok) throw new Error('redis ' + r.status);
  return (await r.json()).map((x) => {
    if (x.error) throw new Error('redis ' + x.error);
    return x.result;
  });
}

const clip = (v, n) => (typeof v === 'string' ? v.slice(0, n) : undefined);
const header = (req, k) => {
  const v = req.headers[k];
  return typeof v === 'string' ? decodeURIComponent(v) : undefined;
};

function device(ua) {
  ua = ua || '';
  const os = /Android TV|AFT|BRAVIA|GoogleTV/i.test(ua) ? 'Android TV'
    : /Tizen/i.test(ua) ? 'Tizen' : /Web0S|webOS/i.test(ua) ? 'webOS' : /VIDAA/i.test(ua) ? 'VIDAA'
    : /Android/i.test(ua) ? 'Android' : /iPhone|iPad/i.test(ua) ? 'iOS' : /Windows/i.test(ua) ? 'Windows'
    : /Mac OS/i.test(ua) ? 'macOS' : /Linux/i.test(ua) ? 'Linux' : 'other';
  const bot = /bot|crawl|spider|slurp|preview|facebookexternalhit|WhatsApp|TelegramBot|curl|wget|python/i.test(ua);
  const kind = bot ? 'bot' : /Mobile|iPhone/i.test(ua) ? 'phone' : /TV|Tizen|Web0S|VIDAA|AFT|BRAVIA/i.test(ua) ? 'tv'
    : /iPad|Tablet|Android/i.test(ua) ? 'tablet' : 'desktop';
  const browser = /Edg\//.test(ua) ? 'Edge' : /OPR\//.test(ua) ? 'Opera' : /SamsungBrowser/.test(ua) ? 'Samsung'
    : /Chrome\//.test(ua) ? 'Chrome' : /Firefox\//.test(ua) ? 'Firefox' : /Safari\//.test(ua) ? 'Safari'
    : /PrayerTimesTV|Dart/.test(ua) ? 'app' : 'other';
  return { os, kind, browser };
}

/// Builds one event from the request (place, device, visitor hash) plus [fields] and stores it.
async function logEvent(req, fields) {
  if (!enabled()) return;
  const ua = clip(req.headers['user-agent'], 300) || '';
  const ip = (header(req, 'x-forwarded-for') || '').split(',')[0].trim();
  const day = new Date().toISOString().slice(0, 10);
  const ev = {
    t: new Date().toISOString(),
    ...fields,
    country: header(req, 'x-vercel-ip-country'),
    region: header(req, 'x-vercel-ip-country-region'),
    city: header(req, 'x-vercel-ip-city'),
    ...device(ua),
    visitor: crypto.createHmac('sha256', TOKEN).update(ip + '|' + ua).digest('hex').slice(0, 10),
    ua,
  };
  const cmds = [
    ['LPUSH', 'log', JSON.stringify(ev)],
    ['LTRIM', 'log', 0, KEEP - 1],
    ['HINCRBY', 'count:' + day, ev.e, 1],
    ['HINCRBY', 'count:all', ev.e, 1],
  ];
  if (ev.install) cmds.push(['HSET', 'installs', ev.install, JSON.stringify(ev)]); // latest state per TV
  try {
    await redis(cmds);
  } catch (_) {
    /* never break the page or the download over a log line */
  }
}

module.exports = { redis, logEvent, enabled, clip };
