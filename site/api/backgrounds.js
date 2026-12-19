// What the apps read: /backgrounds/backgrounds.json (the published list) and the photos added in
// the panel, /backgrounds/<id>-<l|p|s>.jpg. Photos in site/backgrounds are served as static files
// and never reach this function.
const { redis, enabled, lists, fileKey } = require('./_photos');

module.exports = async function handler(req, res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  const name = req.query.file;
  try {
    if (name === undefined) {
      const { live } = await lists();
      res.setHeader('Content-Type', 'application/json; charset=utf-8');
      res.setHeader('Cache-Control', 'public, max-age=0, must-revalidate');
      res.setHeader('Vercel-CDN-Cache-Control', 'max-age=30');
      return res.status(200).send(JSON.stringify(live));
    }
    const m = /^([a-z0-9-]{1,60})-([lps])$/.exec(String(name));
    const [data] = m && enabled() ? await redis([['GET', fileKey(m[1], m[2])]]) : [null];
    if (!data) {
      res.setHeader('Cache-Control', 'no-store');
      return res.status(404).send('Not found');
    }
    res.setHeader('Content-Type', 'image/jpeg');
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.setHeader('Cache-Control', 'public, max-age=31536000, immutable');
    res.setHeader('Vercel-CDN-Cache-Control', 'max-age=31536000');
    return res.status(200).send(Buffer.from(data, 'base64'));
  } catch (_) {
    // The apps keep their saved list when this fails.
    res.setHeader('Cache-Control', 'no-store');
    return res.status(503).send('Photo storage not reachable');
  }
};
