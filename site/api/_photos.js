// Background photos kept in Upstash Redis, beside the usage log (see _log.js).
//   bg:live            the published list (JSON); absent = nothing published from the panel yet
//   bg:draft           the panel's list; absent = same as live
//   bg:used            ids ever added in the panel; never reused, files are cached for a year
//   bg:file:<id>-<s>   one JPEG, base64; s = l (wide), p (upright), s (preview)
// _backgrounds.json: the first list, used only until the panel publishes one (no files kept here).
const { redis, enabled } = require('./_log');
const first = require('./_backgrounds.json');

const SIZES = ['l', 'p', 's'];
const ID = /^[a-z0-9]+(-[a-z0-9]+)*$/;
const fileKey = (id, size) => `bg:file:${id}-${size}`;

/// Both lists. Throws when the store cannot be read, so old lists never pass for new ones.
async function lists() {
  const copy = (list) => JSON.parse(JSON.stringify(list)); // callers edit the draft
  if (!enabled()) return { live: copy(first), draft: copy(first) };
  const [live, draft] = await redis([['GET', 'bg:live'], ['GET', 'bg:draft']]);
  const published = live ? JSON.parse(live) : copy(first);
  return { live: published, draft: draft ? JSON.parse(draft) : copy(published) };
}

module.exports = { redis, enabled, lists, first, fileKey, SIZES, ID };
