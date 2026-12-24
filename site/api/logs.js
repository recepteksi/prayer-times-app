// Private log page: /logs?key=<LOG_KEY>   (CSV of the newest events: &csv=1, more rows: &n=5000)
// Shows counts per day, the TVs that report in, and the newest events one by one.
const keyOk = require('./_key');
const { redis, enabled } = require('./_log');

const esc = (s) => String(s == null ? '' : s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const tr = (iso) => new Date(iso).toLocaleString('tr-TR', { timeZone: 'Europe/Istanbul', dateStyle: 'short', timeStyle: 'medium' });
const EVENTS = ['view', 'click', 'download', 'app_open', 'ping'];
const COLS = ['t', 'e', 'path', 'target', 'ref', 'country', 'city', 'kind', 'os', 'browser', 'visitor', 'install', 'v', 'place', 'design', 'colors', 'platform', 'model', 'sleep', 'off', 'ua'];

module.exports = async function handler(req, res) {
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('X-Robots-Tag', 'noindex, nofollow');
  if (!keyOk(req.query.key)) return res.status(404).send('Not found');
  if (!enabled()) return res.status(503).send('Log storage not connected (Upstash Redis env vars missing).');

  const n = Math.min(Math.max(parseInt(req.query.n, 10) || 500, 1), 100000);
  const days = [...Array(30)].map((_, i) => new Date(Date.now() - i * 864e5).toISOString().slice(0, 10));
  const out = await redis([['LRANGE', 'log', 0, n - 1], ['HGETALL', 'count:all'], ['HGETALL', 'installs'], ...days.map((d) => ['HGETALL', 'count:' + d])]);
  const events = (out[0] || []).map((s) => { try { return JSON.parse(s); } catch (_) { return {}; } });

  if (req.query.csv) {
    // A cell a visitor wrote (path, ref, ua) that starts like a formula is kept as text in Excel.
    const cell = (v) => { const t = String(v == null ? '' : v); return /^[=+\-@\t\r]/.test(t) ? "'" + t : t; };
    const q = (v) => '"' + cell(v).replace(/"/g, '""') + '"';
    res.setHeader('Content-Type', 'text/csv; charset=utf-8');
    res.setHeader('Content-Disposition', 'attachment; filename="prayer-times-log.csv"');
    return res.send('﻿' + [COLS.join(','), ...events.map((ev) => COLS.map((c) => q(ev[c])).join(','))].join('\n'));
  }

  const hash = (arr) => { const o = {}; for (let i = 0; arr && i < arr.length; i += 2) o[arr[i]] = arr[i + 1]; return o; };
  const all = hash(out[1]);
  const tvs = Object.values(hash(out[2])).map((s) => JSON.parse(s)).sort((a, b) => (a.t < b.t ? 1 : -1));
  const recent = (ms) => tvs.filter((x) => Date.now() - Date.parse(x.t) < ms).length;
  const perDay = days.map((d, i) => [d, hash(out[3 + i])]);

  const row = (cells, tag = 'td') => '<tr>' + cells.map((c) => `<${tag}>${esc(c)}</${tag}>`).join('') + '</tr>';
  const html = `<!DOCTYPE html><html lang="tr"><head><meta charset="utf-8"><meta name="robots" content="noindex">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>Kayıtlar · Namaz Vakitleri TV</title>
<style>body{font:14px/1.4 system-ui,sans-serif;margin:24px;color:#1b2333;background:#fafaf7}h1{font-size:20px}h2{font-size:16px;margin-top:28px}
table{border-collapse:collapse;font-size:12px;background:#fff}td,th{border:1px solid #e3e1da;padding:3px 7px;text-align:left;white-space:nowrap}
th{background:#f1efe8}.ua{white-space:normal;max-width:360px;color:#777}.tot b{font-size:22px;margin-right:4px}.tot span{display:inline-block;margin-right:28px}
.wrap{overflow-x:auto}</style></head><body>
<h1>Namaz Vakitleri TV · kayıtlar</h1>
<p class="tot">${EVENTS.map((e) => `<span><b>${esc(all[e] || 0)}</b>${e}</span>`).join('')}
<span><b>${recent(2 * 864e5)}</b>TV active (48 h)</span><span><b>${tvs.length}</b>TV ever</span></p>
<p><a href="?key=${esc(req.query.key)}&csv=1&n=100000">CSV (all)</a> · newest ${events.length} events below · times = Turkey</p>
<h2>Last 30 days</h2><table>${row(['day', ...EVENTS], 'th')}${perDay.map(([d, c]) => row([d, ...EVENTS.map((e) => c[e] || '')])).join('')}</table>
<h2>TVs and web boards (last ping each)</h2><div class="wrap"><table>${row(['last seen', 'install', 'version', 'platform', 'place', 'design', 'colors', 'city', 'country', 'model', 'own timer (min)', 'screen went off (time/min after last use/shown)'], 'th')}
${tvs.map((x) => row([tr(x.t), x.install, x.v, x.platform, x.place, x.design, x.colors, x.city, x.country, x.model, x.sleep, x.off])).join('')}</table></div>
<h2>Events</h2><div class="wrap"><table>${row(['time', 'event', 'page / button', 'came from', 'city', 'country', 'device', 'visitor', 'browser'], 'th')}
${events.map((ev) => `<tr><td>${esc(tr(ev.t))}</td><td>${esc(ev.e)}</td><td>${esc(ev.target || ev.path || ev.place || '')}</td><td>${esc(ev.ref || '')}</td><td>${esc(ev.city)}</td><td>${esc(ev.country)}</td><td>${esc([ev.kind, ev.os].join(' · '))}</td><td>${esc(ev.install || ev.visitor)}</td><td class="ua">${esc(ev.ua)}</td></tr>`).join('')}</table></div>
</body></html>`;
  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  res.send(html);
};
