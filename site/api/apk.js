// /apk (and /indir): logs the download, then sends the browser to the newest APK.
// vercel.json rewrites /apk here with ?f=<file>; tool/publish_site.sh keeps that name current.
const { logEvent } = require('./_log');

module.exports = async function handler(req, res) {
  const f = typeof req.query.f === 'string' && /^PrayerTimes-[0-9.]+\.apk$/.test(req.query.f) ? req.query.f : '';
  await logEvent(req, { e: 'download', target: f, ref: req.headers.referer || undefined });
  res.setHeader('Cache-Control', 'no-store');
  res.redirect(302, f ? '/download/' + f : '/');
};
