// The newest release, as the TVs see it: the update.json on Google Drive that every
// release overwrites in place (tool/push_drive.sh, fixed file id). Read server-side
// (Drive sends no CORS headers) and kept in memory a few minutes, so the site always
// offers the newest APK without a redeploy.
const UPDATE_JSON =
  'https://drive.google.com/uc?export=download&id=1LSt3wycu5MQF4kYpSrynFee8W9EoIiua';
const KEEP_MS = 10 * 60 * 1000;

let cached = null;
let cachedAt = 0;

async function latest() {
  if (cached && Date.now() - cachedAt < KEEP_MS) return cached;
  const r = await fetch(UPDATE_JSON, { redirect: 'follow' });
  if (!r.ok) throw new Error('Drive update.json: HTTP ' + r.status);
  const m = await r.json();
  if (!m.versionName || !m.apk) throw new Error('Drive update.json: missing fields');
  cached = m;
  cachedAt = Date.now();
  return m;
}

module.exports = { latest };
