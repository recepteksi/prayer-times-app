// Tests for site/api/voice.js with Google Drive played by a fake. Run: node --test tool/site_tests/voice_test.js
const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('path');

const api = path.join(__dirname, '..', '..', 'site', 'api');
const voice = require(path.join(api, 'voice.js'));
const [id] = require(path.join(api, '_voice_ids.json'));

async function ask(status, body, query = { id, part: '0' }) {
  global.fetch = async () => new Response(body, { status });
  const out = { headers: {} };
  const res = {
    status(s) { out.status = s; return res; },
    setHeader(k, v) { out.headers[k] = v; return res; },
    send(b) { out.body = b; return res; },
  };
  await voice({ query }, res);
  return out;
}

test('a part of a voice is cached for a year', async () => {
  const r = await ask(206, 'sound');
  assert.equal(r.status, 200);
  assert.equal(String(r.body), 'sound');
  assert.match(r.headers['Cache-Control'], /s-maxage=31536000/);
});

// 2026-12-23: Drive's "too many downloads" page came with 200 and would have stayed a year as sound.
test("Drive's own page instead of the sound is refused and never cached", async () => {
  const r = await ask(200, '<html>Quota exceeded</html>');
  assert.equal(r.status, 502);
  assert.equal(r.headers['Cache-Control'], 'no-store');
});

test('only our own voice files', async () => {
  assert.equal((await ask(206, 'x', { id: 'other', part: '0' })).status, 400);
});
