// Tests for site/api/t.js and logs.js with Redis played by a fake. Run: node --test tool/site_tests/report_test.js
process.env.KV_REST_API_URL = 'http://redis.test';
process.env.KV_REST_API_TOKEN = 'token';
process.env.LOG_KEY = 'secret-key-for-tests';
const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('path');

const api = path.join(__dirname, '..', '..', 'site', 'api');
const report = require(path.join(api, 't.js'));
const logs = require(path.join(api, 'logs.js'));

function answer() {
  const out = {};
  const res = {
    status(s) { out.status = s; return res; },
    setHeader() { return res; },
    send(b) { out.body = b; return res; },
    end() { return res; },
  };
  return { out, res };
}

const eight = Array(8).fill('12-24 10:48/1440/board').join(',');

test('why a screen went dark is stored whole, eight times of it', async () => {
  let stored;
  global.fetch = async (_, o) => {
    const commands = JSON.parse(o.body);
    stored = JSON.parse(commands[0][2]);
    return new Response(JSON.stringify(commands.map(() => ({ result: 1 }))));
  };
  const { res } = answer();
  await report({ method: 'GET', headers: {}, query: { e: 'ping', install: 'a', model: 'PEAQ 32A7000', sleep: '240', off: eight } }, res);
  assert.equal(stored.model, 'PEAQ 32A7000');
  assert.equal(stored.sleep, '240');
  assert.equal(stored.off, eight);
});

test('the log page shows it, and nothing a sender wrote runs there', async () => {
  const tv = { t: '2026-12-24T10:00:00Z', install: 'a', model: '<script>x</script>', sleep: '240', off: eight };
  global.fetch = async (_, o) => new Response(JSON.stringify(JSON.parse(o.body).map((c) => ({
    result: c[0] === 'LRANGE' ? [JSON.stringify(tv)] : c[1] === 'installs' ? ['a', JSON.stringify(tv)] : [],
  }))));
  const page = answer();
  await logs({ query: { key: process.env.LOG_KEY }, headers: {} }, page.res);
  assert.ok(page.out.body.includes(eight));
  assert.ok(!page.out.body.includes('<script>x'));
  const csv = answer();
  await logs({ query: { key: process.env.LOG_KEY, csv: '1' }, headers: {} }, csv.res);
  assert.ok(csv.out.body.includes('"240","' + eight + '"'));
});
