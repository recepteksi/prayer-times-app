// /api/latest: the newest release's version, size and date for the download page.
const { latest } = require('./_latest');

module.exports = async function handler(req, res) {
  try {
    const m = await latest();
    res.setHeader('Cache-Control', 'public, s-maxage=600, stale-while-revalidate=86400');
    res.status(200).json({
      versionName: m.versionName,
      versionCode: m.versionCode,
      size: m.size,
      date: m.date,
      sha256: m.sha256,
    });
  } catch (e) {
    res.setHeader('Cache-Control', 'no-store');
    res.status(502).json({ error: 'unavailable' });
  }
};
