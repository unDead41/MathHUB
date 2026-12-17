// Browser E2E against a running Flutter build with real Realtime rooms.
// See royale/ROOM_TESTS.md. Only read game state. Inputs go through the UI.
import assert from 'node:assert/strict';
import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { parseArgs } from 'node:util';
import { setTimeout as sleep } from 'node:timers/promises';
import { chromium } from 'playwright';

const { values } = parseArgs({
  options: {
    url: { type: 'string' },
    live: { type: 'boolean' },
    capacity: { type: 'boolean' },
    play20: { type: 'boolean' },
    relay: { type: 'boolean' },
    socket: { type: 'boolean' },
    video: { type: 'boolean' },
    headed: { type: 'boolean' },
  },
});
assert(Boolean(values.live) !== Boolean(values.url), 'Choose --live or --url http://127.0.0.1:53213/');
assert(!(values.relay && values.socket), 'Choose one transport test at a time');
const url = new URL(values.live ? 'https://undead41.github.io/MathHUB/' : values.url);
url.hash = '/royale';
const started = new Date();
const output = fileURLToPath(
  new URL(
    '../output/playwright/royale-room/' + started.toISOString().replaceAll(':', '-') + '/',
    import.meta.url,
  ),
);
await mkdir(output, { recursive: true });
const report = {
  target: url.origin + url.pathname + url.hash,
  started,
  steps: [],
  matches: [],
  realtime: {},
  errors: [],
};
console.log('Evidence:', output);
const browser = await chromium.launch({
  headless: !values.headed,
  args: [
    '--enable-unsafe-swiftshader',
    '--disable-background-timer-throttling',
    '--disable-renderer-backgrounding',
    '--disable-backgrounding-occluded-windows',
  ],
});
const sessions = [];
const names = ['Alya', 'Alexandra1', ...Array.from({ length: 18 }, (_, i) => 'P' + (i + 3))];
function pass(check) {
  report.steps.push({ check, seconds: Math.round((Date.now() - started.getTime()) / 1000) });
  console.log('PASS', check);
}
const shot = (s, name) =>
  s.page.screenshot({
    path: output + name + '-' + s.id + '.png',
    timeout: 8000,
    mask: [s.arena.locator('code')],
    maskColor: '#617596',
  });
const button = (s, name) => s.page.getByRole('button', { name, exact: true }).first();
const action = (s, name) => s.arena.locator('article [data-act="' + name + '"]');
const title = (s, name) => s.arena.locator('article h1').getByText(name, { exact: true }).waitFor();
const codeBox = (s) => s.page.getByRole('textbox', { name: 'Room code' });
const press = (s, target) => (s.phone ? target.tap() : target.click());

async function open(id, phone = false) {
  const english = id !== 'host';
  const viewport = phone ? { width: 390, height: 844 }
    : id === 'host' ? { width: 1280, height: 960 } : { width: 480, height: 640 };
  const record = values.video && (phone || !english);
  const page = await browser.newPage({
    viewport,
    reducedMotion: id.startsWith('p') ? 'reduce' : 'no-preference',
    hasTouch: phone,
    recordVideo: record ? { dir: output, size: viewport } : undefined,
  });
  const s = { id, page, phone, arena: page.locator('mathhub-royale'), english };
  sessions.push(s);
  page.setDefaultTimeout(values.relay ? 35000 : 24000);
  // Keep counts only. WebSocket URLs and packet payloads contain session data.
  const traffic = (report.realtime[id] = { sent: 0, received: 0, signals: 0 });
  page.on('request', (request) => {
    if (request.method() === 'POST' && new URL(request.url()).pathname.endsWith('/api/broadcast'))
      traffic.signals++;
  });
  page.on('websocket', (ws) => {
    if (!new URL(ws.url()).pathname.includes('/realtime/v1/websocket')) return;
    ws.on('framesent', () => traffic.sent++);
    ws.on('framereceived', () => traffic.received++);
  });
  page.on('pageerror', (e) => {
    report.errors.push(id + ': ' + e.message);
    console.error(id, Date.now() - started.getTime(), e.name, e.stack?.split('\n').slice(0, 7).join('\n')
      .replace(/https?:\/\/[^\s)]+/g, '[url]'));
  });
  page.on('response', (r) => {
    if (r.status() >= 400) report.errors.push(id + ': HTTP ' + r.status() + ' ' + new URL(r.url()).pathname);
  });
  if (english)
    await page.addInitScript(() => {
      localStorage.setItem('flutter.mathhub.english', 'true');
      localStorage.setItem('flutter.mathhub.dark', 'true');
    });
  if (values.socket) await page.addInitScript(() => { window.RTCPeerConnection = undefined; });
  await page.goto(url.href, { waitUntil: 'domcontentloaded', timeout: 60000 });
  if (values.relay) {
    await page.locator('meta[name="mathhub-turn"]').evaluate(meta => {
      if (!meta.content) throw Error('TURN endpoint not configured');
      meta.dataset.policy = 'relay';
    });
  }
  await page.locator('flutter-view').waitFor({ timeout: 45000 });
  await page.locator('#splash').waitFor({ state: 'detached', timeout: 45000 });
  // CanvasKit and skwasm expose Flutter controls after accessibility is enabled.
  await page
    .locator('flt-semantics-placeholder')
    .first()
    .evaluate((el) => el.click());
  await press(s, button(s, english ? 'Play with friends' : 'Main dengan kawan'));
  if (phone) {
    await press(s, button(s, 'Galaxy Purple'));
    await page.mouse.move(175, 595);
    await page.mouse.wheel(0, 320);
    await sleep(550);
    s.cdp = await page.context().newCDPSession(page);
  } else if (english) {
    await page.mouse.move(225, 410);
    await page.mouse.wheel(0, 850);
    await sleep(450);
  }
  return s;
}

async function type(s, field, text) {
  await press(s, field);
  // Flutter moves focus from the semantics proxy to a native editing element.
  await s.page.waitForFunction(
    () =>
      !!document.querySelector('flt-text-editing-host input:focus, flt-text-editing-host textarea:focus') ||
      document.activeElement?.matches('input,textarea'),
  );
  await s.page.keyboard.press('ControlOrMeta+a');
  await s.page.keyboard.insertText(text);
}
async function join(s, code) {
  await type(s, codeBox(s), code.toLowerCase());
  // Wait for Flutter's native editor to settle before submitting. On a
  // loaded machine, it can replace the focused editor just after focus.
  const editor = s.page.locator('flt-text-editing-host input:focus, input:focus').first();
  await sleep(120);
  if ((await editor.inputValue()).length !== code.length) {
    await s.page.keyboard.press('ControlOrMeta+a');
    await s.page.keyboard.type(code.toLowerCase(), { delay: 25 });
  }
  assert.equal((await editor.inputValue()).length, code.length);
  await press(s, button(s, 'Join room'));
}
async function lobby(s, count) {
  await s.arena
    .locator('.person')
    .nth(count - 1)
    .waitFor();
  const roster = await s.arena.locator('.person strong').allTextContents();
  assert.deepEqual(roster, names.slice(0, count));
}
async function exit(s) {
  await press(s, action(s, 'exit'));
  await s.arena.waitFor({ state: 'detached' });
}
async function forPlayers(players, fn) {
  return Promise.all(players.map(fn));
}
async function ready(players, code) {
  for (const s of players) {
    await lobby(s, 2);
    assert.equal(await s.arena.locator('code').textContent(), code);
    assert.equal(await action(s, 'start').count(), s.english ? 0 : 1);
  }
}
async function verifyRelay(host, phase) {
  // A selected pair may have just changed as gathering ends. Let both
  // directions send their next heartbeat before checking byte counters.
  const deadline = Date.now() + 8000;
  do {
    const routes = await host.arena.evaluate(el => Promise.all([...el.room.links.values()].map(async ({pc}) => {
      const stats = await pc.getStats();
      const transport = [...stats.values()].find(x => x.type === 'transport' && x.selectedCandidatePairId);
      const pair = stats.get(transport?.selectedCandidatePairId);
      return {
        local: stats.get(pair?.localCandidateId)?.candidateType,
        remote: stats.get(pair?.remoteCandidateId)?.candidateType,
        state: pair?.state, sent: pair?.bytesSent, received: pair?.bytesReceived,
      };
    })));
    report[phase] = routes;
    if (routes.length === 19 && routes.every(p => p.local === 'relay' && p.remote === 'relay' &&
      p.state === 'succeeded' && p.sent > 0 && p.received > 0)) {
      pass('19 TURN connections confirmed by ICE and bidirectional traffic (' + phase + ')');
      return;
    }
    await sleep(400);
  } while (Date.now() < deadline);
  assert.fail('TURN checks incomplete at ' + phase + ' ' + JSON.stringify(report[phase]));
}
async function capacity(players, code) {
  const [host] = players;
  const fullRoom = [...players];
  for (let i = 3; i <= 20; i++) {
    const peer = await open('p' + i);
    fullRoom.push(peer);
    await join(peer, code);
    await lobby(peer, i);
    console.log('Joined', i);
  }
  await forPlayers(fullRoom, (s) => lobby(s, 20));
  assert.equal(await host.arena.evaluate(el => el.room.connected), 19);
  if (values.relay) await verifyRelay(host, 'beforeMatch');
  if (values.socket) {
    const sockets = await host.arena.evaluate(el =>
      [...el.room.links.values()].filter(p => !p.pc && p.channel instanceof WebSocket && p.channel.readyState === 1).length);
    assert.equal(sockets, 19);
    pass('All 19 links use backup WebSockets with WebRTC disabled');
  }
  await shot(host, 'full');
  await shot(players[1], 'full');
  const extra = await open('extra');
  await join(extra, code);
  await title(extra, 'Room is full');
  await shot(extra, 'rejected');
  await exit(extra);
  await lobby(host, 20);
  pass('20 participants, 19 guest connections, 21st rejected');
  const signals = () => Object.values(report.realtime).reduce((sum, r) => sum + r.signals, 0);
  const setup = signals();
  assert(setup >= 40, 'Missing Realtime setup requests');
  await start(fullRoom);
  if (values.play20) {
    assert(await play(fullRoom, 'full'), 'Full room did not reach round 3');
    pass('All 20 sessions completed a three-round match');
  } else {
    await forPlayers(fullRoom, async (s) => {
      const shield = s.arena.locator('[data-act=shield]:enabled');
      await press(s, shield);
    });
    await until(host, v => v.players.every(p => p.shield === 0), '20 shields spent');
    await forPlayers(fullRoom, (s, i) => s.page.keyboard.down(i % 2 ? 'd' : 'a'));
    await sleep(900);
    await forPlayers(fullRoom, (s, i) => s.page.keyboard.up(i % 2 ? 'd' : 'a'));
    await shot(fullRoom.at(-1), 'twenty-active');
    await results(fullRoom, 'timeout', [1]);
    pass('20 clients controlled distinct players and completed the timeout match');
  }
  assert.equal(signals(), setup, 'No extra signaling during play');
  if (values.relay) await verifyRelay(host, 'afterMatch');
  pass('No additional Realtime signaling during the match');
  await forPlayers(fullRoom.slice(2), async (s) => {
    await exit(s);
    await s.page.close();
  });
  await forPlayers(players, (s) => s.arena.locator('.person').nth(2).waitFor({ state: 'detached' }));
  await ready(players, code);
  pass('Departures update both rosters');
  return extra;
}

async function state(s) {
  return s.arena.evaluate((el) => {
    const m = el.match,
      g = m.game;
    return {
      status: m.status,
      round: g.round,
      screen: g.screen,
      phase: g.subPhase,
      index: m.index,
      timer: g.timer,
      count: g.players.length,
      human: g.players.filter((p) => p.isHuman).length,
      players: g.players
        .filter((p) => p.isHuman)
        .map((p) => ({
          x: p.x,
          y: p.y,
          alive: p.alive,
          name: p.name,
          avatar: p.palette.id,
          shield: p.shieldCharges,
          finished: p.finishedRound1,
          crowns: p.crowns,
          bridge: p.chosenBridge,
          zone: p.chosenZone,
        })),
    };
  });
}
async function until(s, check, what, timeout = 18000) {
  const deadline = Date.now() + timeout;
  let v;
  do {
    v = await state(s);
    if (check(v)) return v;
    if (v.status !== 'playing') break;
    await sleep(100);
  } while (Date.now() < deadline);
  throw Error(s.id + ' did not reach ' + what + ': ' + JSON.stringify(v));
}
async function start(players) {
  await action(players[0], 'start').click();
  await forPlayers(players, async (s, i) => {
    await s.arena.locator('canvas').waitFor();
    const v = await state(s);
    assert.equal(v.round, 1);
    assert.equal(v.screen, 'playing');
    assert.equal(v.index, i);
    assert.equal(v.count, 20);
    assert.equal(v.human, players.length);
    assert.deepEqual(
      v.players.slice(0, 2).map((p) => p.avatar),
      ['kuning-cyber', 'ungu-galaksi'],
    );
    assert.deepEqual(
      v.players.map((p) => [p.name, p.shield, p.alive, p.crowns]),
      names.slice(0, players.length).map((name) => [name, 1, true, 0]),
    );
  });
}
async function pause(players, late, code) {
  const [host, guest] = players;
  await host.page.keyboard.press('Escape');
  await title(host, 'Permainan dijeda');
  await title(guest, 'Paused by host');
  const frozen = (await state(host)).timer;
  await shot(guest, 'pause');
  if (late) {
    await join(late, code);
    await title(late, 'Game already started');
    await shot(late, 'rejected-late');
    await exit(late);
    await late.page.close();
    pass('Late join rejected');
  }
  await sleep(950);
  for (const s of players) assert(Math.abs((await state(s)).timer - frozen) < 0.002);
  await action(host, 'pause').click();
  await forPlayers(players, (s) => s.arena.locator('#shade').waitFor({ state: 'hidden' }));
  await until(guest, (v) => v.timer < frozen - 0.1, 'resumed clock');
  pass('Host pause freezes both clocks, resume synchronizes');
}

// Positions are relative to the visible canvas. Aim at the start line before
// crossing, so a diagonal drag doesn't put a player in the wrong lane.
async function aim(s, x, y, move = false) {
  const box = await s.arena.locator('canvas').boundingBox();
  const scale = Math.min(box.width / 1050, box.height / 750);
  const point = { x: box.x + box.width / 2 + x * scale, y: box.y + y * box.height };
  if (s.phone) {
    await s.cdp.send('Input.dispatchTouchEvent', {
      type: move ? 'touchMove' : 'touchStart',
      touchPoints: [point],
    });
  } else {
    await s.page.mouse.move(point.x, point.y);
    if (!move) await s.page.mouse.down();
  }
}
async function release(s) {
  if (s.phone) await s.cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  else await s.page.mouse.up();
}
async function choice(players, round) {
  await forPlayers(players, (s) => s.arena.locator('.lane-' + round + '-0').waitFor());
  const [a, ...others] = await forPlayers(players, (s) => s.arena.locator('#odds b').allTextContents());
  for (const odds of others) assert.deepEqual(a, odds);
  assert.equal(a.length, round === 2 ? 4 : 3);
  const ratios = a.map((text) => {
    const [x, y] = text.split('/').map(Number);
    assert(x >= 0 && x <= y && y > 0);
    return x / y;
  });
  const value = round === 2 ? Math.min(...ratios) : Math.max(...ratios);
  return ratios.indexOf(value);
}
async function play(players, attempt) {
  const [host, guest] = players;
  const rounds = [];
  const full = players.length === 20;
  const captures = (name) => forPlayers(full ? [host, guest, players.at(-1)] : players,
    (s) => shot(s, attempt + '-' + name));
  const lane = await choice(players, 1);
  await captures('bridge');
  await forPlayers(players, async (s) => {
    await s.arena.locator('[data-act=shield]:enabled').waitFor();
    if (s.phone) await s.arena.locator('[data-act=shield]').tap();
    else await s.page.keyboard.press('KeyE');
  });
  await forPlayers(players, (s) =>
    until(s, (v) => v.players.every((p) => p.shield === 0), 'all shields activated'),
  );
  const bridge = i => full ? (lane + i) % 3 : lane;
  const laneX = (i) => (bridge(i) - 1) * 294 + (full ? (Math.floor(i / 3) - 3) * 27 : (i ? -38 : 38));
  await forPlayers(players, (s, i) => aim(s, laneX(i), 0.86));
  await until(
    host,
    (v) => v.players.every((p, i) => Math.abs(p.x - 620 - laneX(i)) < 75),
    'aligned with bridge',
    6000,
  );
  await forPlayers(players, (s, i) => aim(s, laneX(i), 0.14, true));
  await forPlayers(players, (s) =>
    until(s, (v) => v.players.every((p) => p.y < 600 || !p.alive), 'all players moving'),
  );
  await captures('crossing');
  await until(host, (v) => v.players.every((p) => p.finished || !p.alive), 'bridge outcome');
  await forPlayers(players, release);
  const crossing = await until(
    guest,
    (v) => v.players.every((p) => p.finished || !p.alive),
    'guest sees bridge outcome',
  );
  assert(crossing.players.every((p, i) => p.bridge === bridge(i)));
  rounds.push(1);
  pass('Same odds, independent movement and shields across desktop and phone');

  for (const round of [2, 3]) {
    // Random outcomes are real. If both humans are out, verify the standings
    // before starting a fresh match from the same room.
    const views = await forPlayers(players, (s) =>
      until(
        s,
        (v) => v.screen === 'gameover' || (v.round === round && v.screen === 'playing'),
        'round ' + round,
        28000,
      ),
    );
    assert.equal(views[0].screen, views[1].screen);
    if (views[0].screen === 'gameover') break;
    assert.deepEqual(
      views[0].players.map((p) => p.alive),
      views[1].players.map((p) => p.alive),
    );
    const alive = players.filter((s, i) => views[0].players[i].alive);
    assert(alive.length > 0);
    const pick = await choice(players, round);
    rounds.push(round);
    await forPlayers(players, (s) => until(s, (v) => v.phase === 'active', 'active phase'));
    if (round === 2) {
      await forPlayers(alive, (s) => aim(s, pick % 2 ? 210 : -210, pick < 2 ? 0.28 : 0.72));
      await sleep(1650);
      await forPlayers(alive, release);
      await captures('laser');
      await forPlayers(players, (s) =>
        until(s, (v) => v.players.every((p) => !p.alive || p.zone === pick), 'laser selection', 14000),
      );
    } else {
      await forPlayers(alive, (s) => aim(s, (pick - 1) * 281, 0.545));
      await until(host, (v) => v.timer <= 13, 'gacha play', 28000);
      await captures('gacha');
      await until(host, (v) => v.timer <= 1, 'end of gacha', 26000);
      await forPlayers(alive, release);
    }
    pass('Round ' + round + ' on ' + players.length + ' screens, ' + alive.length + ' human player(s) still active');
  }
  await results(players, attempt, rounds);
  return rounds.length === 3;
}
async function results(players, attempt, rounds) {
  await forPlayers(players, (s) => s.arena.locator('.podium').waitFor({ timeout: 45000 }));
  const boards = await forPlayers(players, async (s, i) => {
    const readRows = (rows) =>
      rows.map((r) => [r.querySelector('bdi').textContent, Number(r.querySelector('.score').textContent)]);
    const rows = await s.arena.locator('.board li').evaluateAll(readRows);
    assert.equal(rows.length, 20);
    assert(rows.every(([name, crowns]) => name && Number.isInteger(crowns) && crowns >= 0));
    if (attempt === 'timeout') assert((await state(s)).players.every((p) => !p.alive));
    assert.deepEqual(await s.arena.locator('.place').evaluateAll(readRows), rows.slice(0, 3));
    const current = s.arena.locator('.board li[aria-current=true]');
    assert.equal(await current.count(), 1);
    const name = names[i];
    assert.equal(await current.locator('bdi').innerText(), name);
    const rank = rows.findIndex(([n]) => n === name) + 1;
    assert.equal((await s.arena.locator('.personal span').first().innerText()).split(' ')[0], '#' + rank);
    return rows;
  });
  for (const board of boards.slice(1)) assert.deepEqual(boards[0], board);
  report.matches.push({ attempt, clients: players.length, rounds, standings: boards[0] });
  await sleep(1000);
  await forPlayers(players, (s) => shot(s, attempt + '-results'));
  pass('Podium, 20 places and crowns agree. Each player sees their own rank');
  await action(players[0], 'lobby').click();
  await forPlayers(players, (s) => s.arena.locator('code').waitFor());
}

try {
  const host = await open('host');
  const guest = await open('guest', true);
  const players = [host, guest];
  await type(host, host.page.getByRole('textbox', { name: 'Nama pemain' }), 'Alya');
  await type(guest, guest.page.getByRole('textbox', { name: 'Player name' }), 'Alexandra123');
  await join(guest, 'AB1');
  await guest.page
    .getByText('Enter a valid 8-character code.', { exact: false })
    .first()
    .waitFor({ state: 'attached' });
  assert.equal(await guest.arena.count(), 0);
  pass('Invalid code rejected before connecting');
  await button(host, 'Cipta bilik').click();
  await lobby(host, 1);
  const code = await host.arena.locator('code').textContent();
  assert.match(code, /^[A-HJ-NP-Z2-9]{8}$/);
  assert.equal(await action(host, 'start').count(), 0);
  await join(guest, code);
  await ready(players, code);
  await forPlayers(players, (s) => shot(s, 'lobby'));
  pass('Host cannot start alone, phone joins with code, both see capped name and roster');
  const late = values.capacity || values.play20 ? await capacity(players, code) : null;
  let completed = false;
  for (let attempt = 1; attempt <= 3 && !completed; attempt++) {
    await start(players);
    if (attempt === 1) {
      await forPlayers(players, (s) => s.arena.locator('[data-act=shield]:enabled').waitFor());
      await pause(players, late, code);
    }
    completed = await play(players, attempt);
    await ready(players, code);
  }
  assert(completed, 'Both humans eliminated before round 3 in three games. Full playthrough not covered.');
  await start(players);
  await forPlayers(players, (s) => shot(s, 'rematch'));
  pass('Same room and avatars, clean rematch for both players');
  await host.page.keyboard.press('Escape');
  await title(guest, 'Paused by host');
  await exit(host);
  await title(guest, 'The host closed the room');
  await shot(guest, 'closed');
  await exit(guest);
  await join(guest, code);
  await title(guest, 'Room code not found');
  await shot(guest, 'expired');
  await exit(guest);
  pass('Host exit closes room, old code no longer joins');
  for (const s of sessions) {
    const traffic = report.realtime[s.id];
    assert(traffic.sent && traffic.received, 'Missing Realtime traffic for ' + s.id);
  }
  pass('Bidirectional Realtime traffic on each session');
  assert.deepEqual(report.errors, []);
  report.passed = true;
} catch (e) {
  report.passed = false;
  report.failure = e.message;
  await Promise.allSettled(sessions.filter((s) => !s.page.isClosed()).map((s) => shot(s, 'failure')));
  throw e;
} finally {
  await Promise.allSettled(
    sessions.map(async (s) => {
      if (!s.page.isClosed()) await s.page.close();
      const video = s.page.video();
      if (video) {
        await video.saveAs(output + s.id + '.webm');
        await video.delete();
      }
    }),
  );
  await browser.close();
  await writeFile(output + 'report.json', JSON.stringify(report, null, 2) + '\n');
}
