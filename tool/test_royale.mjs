// Run with Node 22+ from tool/. Exercise the actual TS simulation with a
// loopback channel and a deterministic clock instead of connecting to rooms.
import assert from 'node:assert/strict';
import { buildSync } from 'esbuild';
import { fileURLToPath } from 'node:url';
const {
  outputFiles: [source],
} = buildSync({
  entryPoints: [fileURLToPath(new URL('./royale/match.ts', import.meta.url))],
  bundle: true,
  write: false,
  platform: 'node',
  format: 'esm',
});
const { Match, blank } = await import(
  'data:text/javascript;base64,' + Buffer.from(source.contents).toString('base64')
);

let now = 0,
  seed = 18;
Object.defineProperty(performance, 'now', { value: () => now });
Math.random = () => (seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0) / 4294967296;
const config = { host: true, room: '', name: 'P1', palette: 0 };
const animals = ['kucing-malam', 'arnab-salji', 'beruang-madu', 'dino-limau'];
for (const [i, id] of animals.entries()) {
  const match = new Match({ ...config, palette: 8 + i }, () => assert.fail('solo broadcast'));
  assert.equal(match.local.palette.id, id);
}
const solo = new Match({ ...config, name: 'Alexandra123' }, () => assert.fail('solo broadcast'));
assert.equal(solo.local.name, 'Alexandra1');
const step = (m, keys = blank()) => m.tick(now, 0.04, keys);
function standings(game) {
  const players = game.getFinalRanking();
  assert.equal(players.length, 20);
  assert.equal(new Set(players.map(p => p.id)).size, 20);
  assert.deepEqual(players.filter(p => p.alive), game.getRound3Ranking());
  players.forEach((p, i) => {
    if (!p.alive) assert.equal(p.eliminationRank, i + 1);
  });
  return players.map(p => [p.id, p.name, p.crowns, p.alive]);
}
assert.equal(solo.game.players.length, 20);
assert.equal(solo.game.players.filter((p) => p.isHuman).length, 1);
solo.paused = true;
step(solo);
assert.equal(solo.game.subPhaseTimer, 2.4);
solo.paused = false;
for (let i = 0; i < 520; i++) step(solo);
assert.equal(solo.game.screen, 'gameover');
assert.equal(solo.local.alive, false);
assert.equal(solo.reviews[0].length, 1);
assert.equal(solo.reviews[0][0].round, 1);
assert.equal(solo.game.round, 3);
const first = standings(solo.game);
assert.ok(first[0][2] > 0);
assert.equal(first[solo.local.eliminationRank - 1][0], solo.local.id);
step(solo);
assert.deepEqual(standings(solo.game), first);
solo.start();
assert.equal(solo.local.shieldCharges, 1);
assert.equal(solo.reviews[0].length, 0);

// If everyone times out, retain the knockout order without fabricating a
// finalist or showing any crowns earned in a previous match.
solo.game.subPhase = 'active';
solo.game.timer = 0.01;
for (let i = 0; i < 60; i++) step(solo);
assert.equal(solo.game.screen, 'gameover');
assert.equal(solo.game.getAliveCount(), 0);
assert.ok(standings(solo.game).every(([, , crowns]) => crowns === 0));

let maxBytes = 0;
const peers = [];
function join(host = false) {
  const client = new Match(
    { ...config, host, room: 'TESTROOM', name: 'P' + peers.length, palette: peers.length % 12 },
    (data) => {
      maxBytes = Math.max(maxBytes, data.length);
      for (const other of peers) if (client !== other) other.receive(data);
    },
  );
  peers.push(client);
  step(client);
  return client;
}
const owner = join(true),
  guest = join();
step(owner);
assert.equal(guest.roster.length, 2);
// Only the owning connection can submit a leave or input for a player.
owner.receive(JSON.stringify({kind: 'leave', from: guest.me.id}), 'f'.repeat(24));
assert.equal(owner.roster.length, 2);
owner.receive('{"kind":"control","from":"wrong"}');
owner.receive('bad data');
owner.start();
step(owner);
assert.equal(guest.index, 1);
assert.equal(guest.game.players.filter((p) => p.isHuman).length, 2);
assert.equal(guest.local.palette.id, 'sian-neon');
assert.equal(join().status, 'started');
for (let i = 0; i < 71; i++) {
  now += 40;
  step(guest);
  step(owner);
}
for (let i = 0; i < 12; i++) {
  now += 40;
  step(guest, { ...blank(), moveX: -1, shieldPressed: true, dashPressed: true, jumpPressed: true });
  step(owner);
}
assert.equal(guest.local.shieldCharges, 0);
assert.equal(owner.local.shieldCharges, 1);
assert.ok(owner.game.players[1].x < 480);
assert.ok(guest.local.dashCooldown > 0);
assert.ok(guest.local.z > 0);
owner.paused = true;
const time = owner.game.timer;
for (let i = 0; i < 22; i++) {
  now += 40;
  step(guest);
  step(owner);
}
assert.equal(guest.waitingForHost, true);
assert.equal(owner.game.timer, time);
owner.paused = false;

// Simulate the host losing on the bridge while a friend reaches all three
// rounds. Force certain outcomes here only, so tests do not depend on luck.
owner.start();
const game = owner.game;
for (const b of game.bridges) b.safeProb = 1;
let sawTwo = false,
  sawThree = false;
for (let i = 0; i < 2100 && game.screen !== 'gameover'; i++) {
  now += 40;
  const keys = blank();
  if (game.round === 1) keys.moveY = -1;
  if (game.round === 2) {
    sawTwo = true;
    for (const z of game.zones) z.laserProb = 0;
    keys.moveX = -1;
    keys.moveY = -1;
  }
  if (game.round === 3) {
    sawThree = true;
    const m = game.machines[1];
    const player = guest.local;
    keys.moveX = Math.sign(m.x - player.x);
    keys.moveY = Math.sign(m.padY - player.y);
  }
  step(guest, keys);
  step(owner);
}
for (let i = 0; i < 22; i++) {
  now += 40;
  step(guest);
  step(owner);
}
assert.ok(sawTwo && sawThree);
assert.equal(owner.local.alive, false);
assert.equal(guest.local.alive, true);
assert.equal(game.screen, 'gameover');
assert.equal(guest.game.screen, 'gameover');
assert.equal(guest.reviews[1].length, 3);
assert.equal(guest.reviews[0].length, 1);
assert.deepEqual(standings(guest.game), standings(game));
assert.deepEqual(
  guest.game.players.map((p) => p.crowns),
  game.players.map((p) => p.crowns),
);
assert.ok(maxBytes < 64000);
// The podium must use the game's tiebreakers, not insertion order or a
// separate sort that would disagree with the final-round HUD.
const a = game.players[0], b = game.players[1], c = game.players[2];
for (const p of game.players) p.alive = false;
for (const p of [a, b, c]) Object.assign(p, {alive: true, crowns: 7, smokeHits: 1});
a.smokeHits = 2;
assert.deepEqual(game.getFinalRanking().slice(0, 3), [b, c, a]);
a.crowns++;
assert.deepEqual(game.getFinalRanking().slice(0, 3), [a, b, c]);
owner.lobby();
step(owner);
assert.equal(guest.status, 'waiting');
peers.splice(2);
while (peers.length < 20) join();
step(owner);
assert.ok(peers.every(peer => peer.roster.length === 20));
assert.equal(join().status, 'full');
peers.pop(); // A twenty-first client was refused.
assert.equal(owner.roster.length, 20);
owner.start();
assert.equal(game.players.filter(p => p.isHuman).length, 20);
assert.deepEqual(game.players.slice(8, 12).map(p => p.palette.id), animals);
assert.equal(new Set(peers.map(p => p.me.id)).size, 20);
for (let i = 0; i < 530; i++) {
  now += 40;
  peers.slice(1).forEach(p => step(p));
  step(owner);
}
assert.equal(game.screen, 'gameover');
for (const peer of peers.slice(1)) {
  assert.equal(peer.game.screen, 'gameover');
  assert.deepEqual(peer.game.players.slice(8, 12).map(p => p.palette.id), animals);
  assert.deepEqual(standings(peer.game), standings(game));
  assert.equal(peer.reviews[peer.index].length, 1);
}
owner.leave();
assert.equal(guest.status, 'closed');
console.log(
  'Royale: solo, retry, room, controls, pause, spectator, three rounds, results, full and closed passed. Largest message:',
  maxBytes,
);
