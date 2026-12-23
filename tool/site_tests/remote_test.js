// Tests for site/api/remote.js against an in-memory Redis. Run: node --test tool/site_tests/*_test.js
// (no npm packages; the store's script is played by the fake, step by step as the Lua does).
const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('path');
const crypto = require('crypto');

const site = path.join(__dirname, '..', '..', 'site');

function fakeRedis() {
  const kv = new Map();
  const lists = new Map();
  const sha = (s) => crypto.createHash('sha256').update(s).digest('hex');
  const run = ([c, ...a]) => {
    switch (c) {
      case 'INCR': { const v = (Number(kv.get(a[0])) || 0) + 1; kv.set(a[0], String(v)); return v; }
      case 'EXPIRE': return 1;
      case 'EXISTS': return kv.has(a[0]) ? 1 : 0;
      case 'GET': return kv.get(a[0]) ?? null;
      case 'MGET': return a.map((k) => kv.get(k) ?? null);
      case 'SET': {
        if (a.includes('NX') && kv.has(a[0])) return null;
        kv.set(a[0], a[1]);
        return 'OK';
      }
      case 'LPUSH': { const l = lists.get(a[0]) || []; l.unshift(a[1]); lists.set(a[0], l); return l.length; }
      case 'LTRIM': { const l = lists.get(a[0]) || []; lists.set(a[0], l.slice(a[1], a[2] + 1)); return 'OK'; }
      case 'EVAL': {
        const [, , tokKey, inKey, seenKey, tokHash, count, , now] = a;
        const tok = kv.get(tokKey);
        if (!tok) return -2;
        if (tok !== tokHash) return -1;
        kv.set(seenKey, String(now));
        const l = lists.get(inKey) || [];
        const popped = [];
        while (popped.length < count && l.length) popped.push(l.pop());
        return popped;
      }
      default: throw new Error('fake redis: ' + c);
    }
  };
  return { kv, lists, sha, enabled: () => true, redis: async (cmds) => cmds.map(run) };
}

function load() {
  const fake = fakeRedis();
  const logPath = require.resolve(path.join(site, 'api/_log.js'));
  const apiPath = require.resolve(path.join(site, 'api/remote.js'));
  delete require.cache[apiPath];
  require.cache[logPath] = { id: logPath, filename: logPath, loaded: true, exports: fake };
  const handler = require(apiPath);
  const call = (body, { method = 'POST', ip = '1.2.3.4' } = {}) => new Promise((resolve) => {
    const res = {
      code: 0,
      setHeader() {},
      status(c) { this.code = c; return this; },
      json(d) { resolve({ code: this.code, body: d }); },
    };
    handler({ method, body, headers: { 'x-forwarded-for': ip } }, res);
  });
  return { fake, call };
}

const id = (c) => c.repeat(22);
const token = (c) => c.repeat(43);
const TV = id('T');
const PHONE = id('P');
const msg = (b = 'sealedBody_-1', k = 'set', p = PHONE) => ({ p, k, b });

test('a TV claims its id once; another token cannot take it', async () => {
  const { call } = load();
  assert.equal((await call({ action: 'register', tv: TV, token: token('a') })).code, 200);
  assert.equal((await call({ action: 'register', tv: TV, token: token('a') })).code, 200, 'same TV again');
  const other = await call({ action: 'register', tv: TV, token: token('b') });
  assert.deepEqual([other.code, other.body.error], [403, 'wrong_token']);
});

test('only the token hash is stored, never the token', async () => {
  const { call, fake } = load();
  await call({ action: 'register', tv: TV, token: token('a') });
  const stored = [...fake.kv.values()].join(' ');
  assert.ok(!stored.includes(token('a')));
  assert.equal(fake.kv.get(`rm:${TV}:tok`), fake.sha(token('a')));
});

test('phones leave messages; the TV takes them oldest first, once', async () => {
  const { call } = load();
  await call({ action: 'register', tv: TV, token: token('a') });
  for (const b of ['one', 'two', 'three']) {
    assert.equal((await call({ action: 'send', tv: TV, msg: msg(b) })).code, 200);
  }
  const took = await call({ action: 'take', tv: TV, token: token('a') });
  assert.deepEqual(took.body.messages.map((m) => m.b), ['one', 'two', 'three']);
  assert.deepEqual(took.body.messages[0], msg('one'));
  const again = await call({ action: 'take', tv: TV, token: token('a') });
  assert.deepEqual(again.body.messages, []);
});

test('nobody but the TV can take its messages', async () => {
  const { call } = load();
  await call({ action: 'register', tv: TV, token: token('a') });
  await call({ action: 'send', tv: TV, msg: msg() });
  const wrong = await call({ action: 'take', tv: TV, token: token('b') });
  assert.deepEqual([wrong.code, wrong.body.error], [403, 'wrong_token']);
  const unknown = await call({ action: 'take', tv: id('U'), token: token('a') });
  assert.deepEqual([unknown.code, unknown.body.error], [404, 'unknown_tv']);
  const took = await call({ action: 'take', tv: TV, token: token('a') });
  assert.equal(took.body.messages.length, 1, 'still there for the real TV');
});

test('messages for a TV that never registered are refused', async () => {
  const { call } = load();
  const r = await call({ action: 'send', tv: TV, msg: msg() });
  assert.deepEqual([r.code, r.body.error], [404, 'unknown_tv']);
});

test('only sealed-looking messages of a known kind and size get in', async () => {
  const { call } = load();
  await call({ action: 'register', tv: TV, token: token('a') });
  for (const bad of [
    msg('has spaces'),
    msg('<script>'),
    msg('x'.repeat(6001)),
    msg('ok', 'delete'),
    msg('ok', 'set', 'short'),
    { p: PHONE, k: 'set' },
    null,
  ]) {
    const r = await call({ action: 'send', tv: TV, msg: bad });
    assert.deepEqual([r.code, r.body.error], [400, 'bad_request'], JSON.stringify(bad));
  }
});

test('a TV holds at most 200 messages; the oldest go first', async () => {
  const { call } = load();
  await call({ action: 'register', tv: TV, token: token('a') });
  for (let i = 0; i < 210; i++) {
    await call({ action: 'send', tv: TV, msg: msg(`m${i}`) }, { ip: `10.0.${Math.floor(i / 20)}.1` });
  }
  const all = [];
  for (;;) {
    const got = (await call({ action: 'take', tv: TV, token: token('a') })).body.messages;
    if (!got.length) break;
    all.push(...got);
  }
  assert.equal(all.length, 200);
  assert.equal(all[0].b, 'm10');
  assert.equal(all.at(-1).b, 'm209');
});

test('one address can send only so much a minute', async () => {
  const { call } = load();
  await call({ action: 'register', tv: TV, token: token('a') }, { ip: '9.9.9.9' });
  let last;
  for (let i = 0; i < 30; i++) last = await call({ action: 'send', tv: TV, msg: msg() });
  assert.equal(last.code, 200);
  const over = await call({ action: 'send', tv: TV, msg: msg() });
  assert.deepEqual([over.code, over.body.error], [429, 'too_many']);
  assert.equal((await call({ action: 'send', tv: TV, msg: msg() }, { ip: '5.5.5.5' })).code, 200);
});

test('the TV leaves one state per phone; each phone reads its own', async () => {
  const { call } = load();
  await call({ action: 'register', tv: TV, token: token('a') });
  const states = { [PHONE]: 'forPhoneP', [id('Q')]: 'forPhoneQ' };
  assert.equal((await call({ action: 'publish', tv: TV, token: token('a'), states })).code, 200);
  assert.equal((await call({ action: 'state', tv: TV, phone: PHONE })).body.state, 'forPhoneP');
  assert.equal((await call({ action: 'state', tv: TV, phone: id('Q') })).body.state, 'forPhoneQ');
  assert.equal((await call({ action: 'state', tv: TV, phone: id('R') })).body.state, null);
});

test('a phone hears when its TV last asked for messages', async (t) => {
  t.mock.timers.enable({ apis: ['Date'], now: 1_800_000_000_000 });
  const { call } = load();
  const ask = async (phone = PHONE) => (await call({ action: 'state', tv: TV, phone })).body;
  await call({ action: 'register', tv: TV, token: token('a') });
  await call({ action: 'publish', tv: TV, token: token('a'), states: { [PHONE]: 'x' } });
  assert.equal((await ask()).seen, -1, 'never took anything');
  await call({ action: 'take', tv: TV, token: token('a') });
  assert.equal((await ask()).seen, 0);
  t.mock.timers.tick(90_000);
  assert.equal((await ask()).seen, 90);
  await call({ action: 'take', tv: TV, token: token('b') });
  assert.equal((await ask()).seen, 90, 'nobody else can make a TV look online');
  assert.deepEqual(await ask(id('R')), { state: null }, 'a stranger learns nothing');
});

test('only the TV can publish, and only sealed-looking states', async () => {
  const { call } = load();
  await call({ action: 'register', tv: TV, token: token('a') });
  const wrong = await call({ action: 'publish', tv: TV, token: token('b'), states: { [PHONE]: 'x' } });
  assert.deepEqual([wrong.code, wrong.body.error], [403, 'wrong_token']);
  for (const states of [{ short: 'x' }, { [PHONE]: 'has space' }, { [PHONE]: 5 }, 'nope', null]) {
    const r = await call({ action: 'publish', tv: TV, token: token('a'), states });
    assert.equal(r.code, 400, JSON.stringify(states));
  }
  const many = Object.fromEntries(Array.from({ length: 21 }, (_, i) => [`${'p'.repeat(20)}${String(i).padStart(2, '0')}`, 'x']));
  assert.equal((await call({ action: 'publish', tv: TV, token: token('a'), states: many })).code, 400);
});

test('anything but a known POST action on a valid id is refused', async () => {
  const { call } = load();
  assert.equal((await call({}, { method: 'GET' })).code, 405);
  assert.equal((await call({ action: 'register', tv: 'short', token: token('a') })).code, 400);
  assert.equal((await call({ action: 'toString', tv: TV })).code, 400);
  assert.equal((await call({ action: 'constructor', tv: TV })).code, 400);
  assert.equal((await call({ action: 'register', tv: TV, token: 'short' })).code, 400);
  assert.equal((await call({ action: 'state', tv: TV, phone: '../x' })).code, 400);
});
