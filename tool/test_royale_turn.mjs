// No real TURN account or internet connection needed for these checks.
import assert from 'node:assert/strict';
import { buildSync } from 'esbuild';
import { fileURLToPath } from 'node:url';
import { runInNewContext } from 'node:vm';
import { issueCredentials, previewServer } from './royale_turn_server.mjs';
import { once } from 'node:events';

const env = { TURN_KEY_ID: 'b'.repeat(32), TURN_KEY_API_TOKEN: 'local-test-only' };
const turn = 'turns:turn.cloudflare.com:443?transport=tcp';
const stun = 'stun:stun.cloudflare.com:3478';
const credentials = await issueCredentials(env, async (url, options) => {
  assert.equal(url, 'https://rtc.live.cloudflare.com/v1/turn/keys/' + env.TURN_KEY_ID + '/credentials/generate-ice-servers');
  assert.equal(options.headers.Authorization, 'Bearer ' + env.TURN_KEY_API_TOKEN);
  assert.equal(JSON.parse(options.body).ttl, 3600);
  return Response.json({iceServers:[
    {urls:[stun]},
    {urls:[turn, 'turn:untrusted.invalid:3478?transport=udp'], username:'test', credential:'temporary',
      secret:env.TURN_KEY_API_TOKEN},
  ]});
});
assert.deepEqual(credentials, {ttl:3600, iceServers:[{urls:[turn], username:'test', credential:'temporary'}]});
await assert.rejects(issueCredentials({}, () => assert.fail()));
await assert.rejects(issueCredentials(env, async () => new Response('', {status:503})));

const origin = 'http://127.0.0.1:54125';
const broker = previewServer(origin, async () => credentials, 0);
await once(broker, 'listening');
try {
  const endpoint = 'http://127.0.0.1:' + broker.address().port + '/ice';
  const post = from => fetch(endpoint, {method:'POST', headers:{Origin:from}});
  assert.equal((await post('https://example.invalid')).status, 403);
  assert.equal((await fetch(endpoint)).status, 403);
  const ok = await post(origin);
  assert.equal(ok.headers.get('Cache-Control'), 'no-store');
  assert.equal(ok.headers.get('Access-Control-Allow-Origin'), origin);
  assert.deepEqual(await ok.json(), credentials);
  for (let i = 1; i < 60; i++) await (await post(origin)).text();
  assert.equal((await post(origin)).status, 429);
} finally {
  broker.close();
}

const bundle = buildSync({
  entryPoints: [fileURLToPath(new URL('./royale/turn.ts', import.meta.url))],
  globalName: 'ice', platform: 'browser', bundle: true, write: false,
}).outputFiles[0].text;
const meta = { content: '', dataset: {} };
let count = 0, fail = false, now = 0;
const js = {
  URL, AbortController, window: {setTimeout}, clearTimeout, Date: {now: () => now},
  document: {querySelector: () => meta, baseURI: 'https://example.test/'},
  location: {hostname:'example.test'},
  fetch: async (url, opts) => {
    count++;
    assert.equal(url.href, 'https://example.test/ice');
    assert.equal(opts.credentials, 'omit');
    assert.equal(opts.cache, 'no-store');
    if (fail) throw Error('offline');
    return Response.json(credentials);
  },
};
runInNewContext(bundle, js);
const {turnConfig} = js.ice;
assert.equal(turnConfig(), undefined);
meta.content = 'http://127.0.0.1:54130/ice';
assert.equal(turnConfig(), undefined);
meta.content = '/ice';
const config = turnConfig();
const results = await Promise.all([
  ...Array.from({length:19}, () => config()),
  ...Array.from({length:19}, () => turnConfig()()),
]);
assert.equal(count, 1);
assert(results.every(c => c.iceTransportPolicy === 'all' && c.iceServers[0].urls === stun &&
  c.iceServers[1].urls[0] === turn));
now += 3550000;
fail = true;
const backup = await config();
assert.equal(count, 2);
assert.equal(backup.iceServers.length, 1);
assert.equal(backup.iceServers[0].urls, stun);
fail = false;
now += 11000;
assert.equal((await config()).iceServers.length, 2);
meta.dataset.policy = 'relay';
const forced = await turnConfig()();
assert.equal(forced.iceTransportPolicy, 'relay');
assert.equal(forced.iceServers.length, 1);
fail = true;
await assert.rejects(turnConfig()());
console.log('PASS short-lived credentials, allowed URLs, cache, renewal, outage fallback and forced TURN');
