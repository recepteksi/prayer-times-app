// /apk (and /indir): logs the download, then sends the browser to the newest APK —
// the same Drive file the TVs update from (see _latest.js), so it is never stale.
const { logEvent } = require('./_log');
const { latest } = require('./_latest');

const FALLBACK =
  'https://drive.usercontent.google.com/download?id=1klwoJZPw9fP30YTwkzBaa18wL1vwz3aI&export=download&confirm=t';

module.exports = async function handler(req, res) {
  let url = FALLBACK;
  let target = 'drive';
  try {
    const m = await latest();
    url = m.apk;
    target = 'PrayerTimes-' + m.versionName + '.apk';
  } catch (e) {}
  await logEvent(req, { e: 'download', target, ref: req.headers.referer || undefined });
  res.setHeader('Cache-Control', 'no-store');
  res.redirect(302, url);
};
