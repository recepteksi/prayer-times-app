// The private pages' key (/logs, /photos): LOG_KEY in the Vercel env, compared in constant time.
const crypto = require('crypto');

module.exports = function keyOk(given) {
  const want = Buffer.from(process.env.LOG_KEY || '');
  if (!want.length || typeof given !== 'string') return false;
  const got = Buffer.from(given);
  return got.length === want.length && crypto.timingSafeEqual(got, want);
};
