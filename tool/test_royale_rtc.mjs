// Real browser data channels, simulated signaling and controls. Default
// mode runs offline. --relay explicitly uses the local Cloudflare broker.
import assert from 'node:assert/strict';
import { fileURLToPath } from 'node:url';
import { buildSync } from 'esbuild';
import { chromium } from 'playwright';

const { outputFiles } = buildSync({
  stdin: {
    contents: "import { Match, blank } from './match'; import { RoyaleRoom } from './room'; window.lab = { Match, blank, RoyaleRoom };",
    resolveDir: fileURLToPath(new URL('./royale/', import.meta.url)),
    loader: 'ts',
  },
  platform: 'browser',
  bundle: true,
  write: false,
});
const browser = await chromium.launch();
try {
  const page = await browser.newPage();
  const relay = process.argv.includes('--relay');
  const outage = process.argv.includes('--turn-offline');
  const socket = process.argv.includes('--socket');
  const migrate = process.argv.includes('--switch');
  assert([relay, outage, socket, migrate].filter(Boolean).length <= 1);
  const origin = 'http://127.0.0.1:54125';
  const errorsFromNetwork = [];
  page.on('response', res => { if (res.status() >= 400) errorsFromNetwork.push(res.status()); });
  const errors = [];
  page.on('pageerror', (err) => errors.push(err.message));
  // Chrome requires an actual local document to call a loopback service.
  if (relay || socket || migrate) {
    await page.goto(origin + '/manifest.json');
    await page.setContent('<!doctype html><meta name="mathhub-turn" content="http://127.0.0.1:54130/ice"' +
      (relay ? ' data-policy="relay">' : '>'));
  } else {
    if (outage) await page.route(origin + '/ice', route => route.abort('failed'));
    await page.route(origin + '/test', (route) =>
      route.fulfill({ contentType: 'text/html', body: '<!doctype html><title>Royale RTC</title>' }));
    await page.goto(origin + '/test');
    if (outage) await page.setContent('<meta name="mathhub-turn" content="/ice">');
  }
  await page.addScriptTag({ content: outputFiles[0].text });
  const stats = await page.evaluate(async ({relay, outage, socket, migrate}) => {
    if (socket) window.RTCPeerConnection = undefined;
    const { Match, blank, RoyaleRoom } = window.lab;
    const peers = new Map();
    const signals = { offer: 0, answer: 0, reject: 0 };
    let dispatching = false;
    const until = async (condition, description, limit = 15000) => {
      const start = performance.now();
      while (!condition()) {
        if (performance.now() - start > limit) throw Error('Timed out waiting for ' + description);
        await new Promise(resolve => setTimeout(resolve, 30));
      }
    };
    let binary = 0, compressed = 0, uncompressed = 0;
    for (const proto of [RTCDataChannel.prototype, WebSocket.prototype]) {
      const send = proto.send;
      proto.send = function (packet) {
        if (packet instanceof ArrayBuffer) {
          compressed += packet.byteLength;
          binary++;
        }
        return send.call(this, packet);
      };
    }
    function add(i) {
      const cfg = { host: i === 0, room: 'test', name: 'Player' + i, palette: i % 3, sound: false };
      const match = new Match(cfg, (raw, kind, to) => {
        if (kind === 'frame') uncompressed += new TextEncoder().encode(raw).length * room.connected;
        room.send(raw, kind, to);
      });
      const room = new RoyaleRoom(match, (raw) => {
        // A synchronous response would mutate Supabase's channel list
        // while its inbox callback is still iterating over subscribers.
        if (dispatching) throw Error('Reentrant signaling');
        const m = JSON.parse(raw);
        if (!Object.hasOwn(signals, m.kind)) throw Error('Game traffic in signaling');
        signals[m.kind]++;
        dispatching = true;
        try {
          void (m.to ? peers.get(m.to) : host).room.receive(raw);
        } finally {
          dispatching = false;
        }
      }, relay || outage || socket || migrate ? undefined : []);
      const player = { match, room, keys: blank() };
      peers.set(match.me.id, player);
      room.start();
      return player;
    }
    const players = Array.from({ length: 20 }, (_, i) => add(i));
    const [host, ...guests] = players;
    let then = performance.now();
    const tick = setInterval(() => {
      const now = performance.now();
      for (const p of peers.values()) {
        if (p === host || p.room.connected) p.match.tick(now, Math.min(0.06, (now - then) / 1000), p.keys);
      }
      then = now;
    }, 16);
    const everyone = (fn) => players.every(({match}) => fn(match));
    const result = {};
    try {
      try {
        await until(() => everyone(m => m.roster.length === 20), '20 participants', 25000);
      } catch {
        const counts = players.reduce((counts, p) => {
          const state = p.match.status;
          counts[state] = (counts[state] ?? 0) + 1;
          return counts;
        }, {});
        throw Error('Incomplete room ' + JSON.stringify({counts, signals, connected:host.room.connected}));
      }
      result.links = host.room.connected;
      if (relay || outage) {
        const routes = await Promise.all([...host.room.links.values()].map(async ({pc}) => {
          const stats = await pc.getStats();
          const transport = [...stats.values()].find(x => x.type === 'transport' && x.selectedCandidatePairId);
          const pair = stats.get(transport.selectedCandidatePairId);
          return stats.get(pair.localCandidateId).candidateType === 'relay' &&
            stats.get(pair.remoteCandidateId).candidateType === 'relay';
        }));
        result.relayPairs = routes.filter(Boolean).length;
      }
      const extra = add(20);
      await until(() => extra.match.status === 'full', 'full room rejection');
      let setup = JSON.stringify(signals);
      host.match.start();
      await until(() => everyone(m => m.playing && m.game.subPhase === 'active'), 'active play');
      result.slots = new Set(players.map(p => p.match.index)).size;
      result.humans = everyone(m => m.game.players.length === 20 && m.game.players.every(p => p.isHuman)
        && m.local.name === m.me.name);
      if (migrate) {
        const before = guests[0].match.index;
        guests[0].room.links.get('').channel.close();
        await until(() => host.room.connected === 19 && guests[0].room.connected === 1 &&
          guests[0].room.links.get('').channel instanceof WebSocket, 'automatic fallback', 7000);
        if (guests[0].match.index !== before || !guests[0].match.playing) throw Error('Seat lost');
        setup = JSON.stringify(signals);
      }
      result.socketLinks = [...host.room.links.values()].filter(p => p.channel instanceof WebSocket).length;
      const startX = host.match.game.players.map(p => p.x);
      for (const p of players) {
        p.keys.shieldPressed = true;
        p.keys.moveX = p.match.index % 2 ? 1 : -1;
      }
      await until(() => everyone(m => !m.local.shieldCharges) &&
        host.match.game.players.every((p, i) => (p.x - startX[i]) * (i % 2 ? 1 : -1) > 3), 'independent controls');
      for (const p of players) p.keys = blank();
      host.match.paused = true;
      await until(() => guests.every(p => p.match.waitingForHost), 'host pause');
      host.match.paused = false;
      await until(() => everyone(m => !m.stopped), 'resume');
      await until(() => everyone(m => m.game.screen === 'gameover'), 'round timeout', 55000);
      const ranks = m => m.game.getFinalRanking().map(p => p.name);
      result.standings = everyone(m => ranks(m).length === 20 && ranks(m).join() === ranks(host.match).join());
      result.quiet = setup === JSON.stringify(signals);
      const late = add(21);
      await until(() => late.match.status === 'started', 'late rejection');
      host.match.lobby();
      await until(() => everyone(m => m.status === 'waiting'), 'return to lobby');
      const leaving = players.pop();
      leaving.match.leave();
      leaving.room.close();
      await until(() => host.room.connected === 18 && everyone(m => m.roster.length === 19), 'seat release');
      players.push(add(22));
      await until(() => everyone(m => m.roster.length === 20), 'seat reuse');
      host.room.close();
      await until(() => players.slice(1).every(p => p.match.status === 'closed'), 'host disconnect');
      return { ...result, signals, binary, compressed, uncompressed };
    } finally {
      clearInterval(tick);
      peers.forEach(p => p.room.close());
    }
  }, {relay, outage, socket, migrate});
  assert.equal(stats.socketLinks, socket ? 19 : migrate ? 1 : 0);
  if (relay) assert.equal(stats.relayPairs, 19);
  if (outage) assert.equal(stats.relayPairs, 0);
  assert.deepEqual(errorsFromNetwork, []);
  assert.deepEqual(errors, []);
  assert.equal(stats.links, 19);
  assert.equal(stats.slots, 20);
  assert(stats.humans && stats.standings && stats.quiet);
  assert(stats.binary > 19 && stats.compressed < stats.uncompressed);
  console.log('PASS simultaneous WebRTC joins, capacity, independent controls, pause, standings, late join, seat reuse and close', stats);
} finally {
  await browser.close();
}
