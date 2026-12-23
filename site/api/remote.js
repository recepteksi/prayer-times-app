// Mailbox between a TV and the phones paired with it in the Prayer Times app. Every message is
// sealed on the devices (NaCl box) with keys that never leave them: this function and the store
// only ever see ciphertext, and nobody here can read or change a TV's settings or announcement.
//
// All calls: POST JSON {action, ...}; ids and tokens never sit in an address.
//   register {tv, token}           a TV claims its id; the first token stays its own
//   send     {tv, msg: {p, k, b}}  a phone leaves a sealed message (k: join|set|leave) for a TV
//   take     {tv, token}           the TV reads and removes its messages, oldest first → {messages}
//   publish  {tv, token, states}   the TV leaves one sealed state per phone id
//   state    {tv, phone}           a phone reads the TV's state sealed for it → {state, seen}
//                                  seen: seconds since the TV last took its messages (-1: never),
//                                  only for a phone the TV left a state for
// Errors: {error: <code>} (bad_request, unknown_tv, wrong_token, too_many, storage_off, …).
//
// Upstash Redis (free plan: 500k commands a month): a TV with phones takes once a minute, one
// command (a script checks the token and pops). Keys live KEEP after their last use:
//   rm:<tv>:tok           sha-256 of the TV's token
//   rm:<tv>:in            sealed messages for the TV (at most MAX_IN)
//   rm:<tv>:out:<phone>   the TV's sealed state for one phone
//   rm:<tv>:seen          when the TV last took its messages (ms): is it online?
//   rm:ip:<hash>:<min>    sends from one address this minute (no raw IP is kept)
const crypto = require('crypto');
const { redis, enabled } = require('./_log');

const KEEP = 60 * 24 * 3600;
const MAX_IN = 200;
const TAKE = 100;
const MAX_BODY = 6000;
const MAX_STATES = 20;
const PER_MINUTE = 30;
const ID = /^[A-Za-z0-9_-]{22}$/;
const TOKEN = /^[A-Za-z0-9_-]{43}$/;
const BODY = /^[A-Za-z0-9_-]+$/;
const KINDS = ['join', 'set', 'leave'];

// Pops up to ARGV[2] messages when ARGV[1] is the token's hash; -1 for a wrong token, -2 for an
// unknown TV. Keeps the TV's keys alive while it is in use and notes when it asked (ARGV[4]).
const TAKE_SCRIPT = `
local tok = redis.call('GET', KEYS[1])
if not tok then return -2 end
if tok ~= ARGV[1] then return -1 end
redis.call('EXPIRE', KEYS[1], ARGV[3])
redis.call('SET', KEYS[3], ARGV[4], 'EX', ARGV[3])
return redis.call('RPOP', KEYS[2], ARGV[2]) or {}`;

class Refused extends Error {
  constructor(code, status = 400) { super(code); this.status = status; }
}
const need = (ok, code, status) => { if (!ok) throw new Refused(code, status); };
const hash = (s) => crypto.createHash('sha256').update(s).digest('hex');

async function limit(req) {
  const ip = String(req.headers['x-forwarded-for'] || '').split(',')[0].trim();
  const who = crypto.createHmac('sha256', process.env.LOG_KEY || 'remote').update(ip).digest('hex').slice(0, 16);
  const key = `rm:ip:${who}:${Math.floor(Date.now() / 60000)}`;
  const [count] = await redis([['INCR', key], ['EXPIRE', key, 120]]);
  need(count <= PER_MINUTE, 'too_many', 429);
}

async function owner(tv, token) {
  need(TOKEN.test(token || ''), 'bad_request');
  const [tok] = await redis([['GET', `rm:${tv}:tok`]]);
  need(tok, 'unknown_tv', 404);
  need(tok === hash(token), 'wrong_token', 403);
}

const actions = {
  async register(req, a) {
    need(TOKEN.test(a.token || ''), 'bad_request');
    await limit(req);
    const key = `rm:${a.tv}:tok`;
    const [set, tok] = await redis([['SET', key, hash(a.token), 'NX', 'EX', KEEP], ['GET', key]]);
    need(set === 'OK' || tok === hash(a.token), 'wrong_token', 403);
    if (set !== 'OK') await redis([['EXPIRE', key, KEEP]]);
    return { ok: true };
  },

  async send(req, a) {
    const m = a.msg || {};
    need(ID.test(m.p || '') && KINDS.includes(m.k), 'bad_request');
    need(typeof m.b === 'string' && m.b.length <= MAX_BODY && BODY.test(m.b), 'bad_request');
    await limit(req);
    const [known] = await redis([['EXISTS', `rm:${a.tv}:tok`]]);
    need(known, 'unknown_tv', 404);
    const key = `rm:${a.tv}:in`;
    await redis([
      ['LPUSH', key, JSON.stringify({ p: m.p, k: m.k, b: m.b })],
      ['LTRIM', key, 0, MAX_IN - 1],
      ['EXPIRE', key, KEEP],
    ]);
    return { ok: true };
  },

  async take(req, a) {
    need(TOKEN.test(a.token || ''), 'bad_request');
    const [got] = await redis([
      ['EVAL', TAKE_SCRIPT, 3, `rm:${a.tv}:tok`, `rm:${a.tv}:in`, `rm:${a.tv}:seen`,
        hash(a.token), TAKE, KEEP, Date.now()],
    ]);
    need(got !== -2, 'unknown_tv', 404);
    need(got !== -1, 'wrong_token', 403);
    const messages = [];
    for (const raw of got || []) {
      try { messages.push(JSON.parse(raw)); } catch (_) { /* a broken entry is dropped */ }
    }
    return { messages };
  },

  async publish(req, a) {
    const states = a.states && typeof a.states === 'object' ? Object.entries(a.states) : null;
    need(states && states.length <= MAX_STATES, 'bad_request');
    for (const [phone, sealed] of states) {
      need(ID.test(phone) && typeof sealed === 'string' && sealed.length <= MAX_BODY && BODY.test(sealed),
        'bad_request');
    }
    await owner(a.tv, a.token);
    if (states.length) {
      await redis(states.map(([phone, sealed]) => ['SET', `rm:${a.tv}:out:${phone}`, sealed, 'EX', KEEP]));
    }
    return { ok: true };
  },

  async state(req, a) {
    need(ID.test(a.phone || ''), 'bad_request');
    const [[state, at]] = await redis([['MGET', `rm:${a.tv}:out:${a.phone}`, `rm:${a.tv}:seen`]]);
    if (!state) return { state: null };
    return { state, seen: at ? Math.max(0, Math.round((Date.now() - Number(at)) / 1000)) : -1 };
  },
};

module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  if (req.method !== 'POST') return res.status(405).json({ error: 'post_only' });
  if (!enabled()) return res.status(503).json({ error: 'storage_off' });
  const a = req.body && typeof req.body === 'object' ? req.body : {};
  const act = Object.prototype.hasOwnProperty.call(actions, a.action) ? actions[a.action] : null;
  if (!act || !ID.test(a.tv || '')) return res.status(400).json({ error: 'bad_request' });
  try {
    return res.status(200).json(await act(req, a));
  } catch (e) {
    if (e instanceof Refused) return res.status(e.status).json({ error: e.message });
    return res.status(502).json({ error: 'storage_unreachable' });
  }
};
