import { AVATAR_PALETTES, TOTAL_PLAYERS, playerName } from './constants';
import { ZonPeluangEngine } from './engine';
import type { InputState, PlayerEntity, AnalisisData } from './types';
import { buildRound1Analisis, buildRound2Analisis, buildRound3Analisis } from './mathGenerators';
import { arcadeAudio } from './audio';

export type Config = {
  english: boolean;
  sound: boolean;
  room: string;
  host: boolean;
  name: string;
  palette: number;
  dark: boolean;
  reduce: boolean;
  contrast: boolean;
  accent: string;
};
type Member = { id: string; name: string; palette: number };
type Review = Pick<AnalisisData, 'round' | 'items'>;
export const blank = (): InputState => ({
  moveX: 0,
  moveY: 0,
  dashPressed: false,
  jumpPressed: false,
  shieldPressed: false,
});

function member(p: Member): Member {
  if (
    !p ||
    !/^[a-f0-9]{24}$/.test(p.id) ||
    !Number.isInteger(p.palette) ||
    !AVATAR_PALETTES[p.palette] ||
    typeof p.name !== 'string'
  )
    throw Error('member');
  return { id: p.id, palette: p.palette, name: playerName(p.name) };
}
function input(p: InputState) {
  const axis = (n: number) => (Number.isFinite(n) ? Math.max(-1, Math.min(1, n)) : 0);
  return {
    moveX: axis(p.moveX),
    moveY: axis(p.moveY),
    dashPressed: !!p.dashPressed,
    jumpPressed: !!p.jumpPressed,
    shieldPressed: !!p.shieldPressed,
  };
}

// Keep the simulation and all random rolls on one device. Peers send only
// their controls. They never report their own position, rank or crown count.
const fields = [
  'x',
  'y',
  'z',
  'vx',
  'vy',
  'vz',
  'facingX',
  'facingY',
  'stridePhase',
  'squish',
  'alive',
  'eliminationRank',
  'eliminationReason',
  'finishedRound1',
  'dashCooldown',
  'dashTimer',
  'shieldActive',
  'shieldTimer',
  'shieldCharges',
  'stunTimer',
  'knockoutAnim',
  'spinAngle',
  'crowns',
  'smokeHits',
  'chosenBridge',
  'chosenZone',
] as const;

export class Match {
  readonly game = new ZonPeluangEngine(() => {});
  readonly me: Member;
  roster: Member[] = [];
  reviews: Review[][] = [];
  private eliminated = new Set<number>();
  index = 0;
  status: 'waiting' | 'playing' | 'missing' | 'full' | 'started' | 'offline' | 'closed' | 'rtc' = 'waiting';
  paused = false;
  private lastSeen = new Map<string, number>();
  private lastInput = new Map<string, number>();
  private lastPing = -Infinity;
  private lastSent = -Infinity;
  private lastHost = performance.now();
  private lastControl = '';
  private queued = blank();
  private serial = 0;
  private owner = '';
  private received = -1;
  private target: number[][] = [];
  private gameId = 0;
  private closed = false;
  private hostPaused = false;
  private sendPacket: (message: string, kind: string, to?: string) => void;
  get local() {
    return this.game.players[this.index];
  }
  get watching() {
    return !!this.local && !this.local.alive;
  }
  get playing() {
    return this.status === 'playing';
  }
  get stopped() {
    return this.paused || this.hostPaused;
  }
  get waitingForHost() {
    return this.hostPaused;
  }

  constructor(
    readonly cfg: Config,
    send: (message: string, kind: string, to?: string) => void,
    peerId?: string,
  ) {
    this.sendPacket = send;
    const id = peerId ?? Array.from(crypto.getRandomValues(new Uint8Array(12)), (v) =>
      v.toString(16).padStart(2, '0'),
    ).join('');
    this.me = member({ id, name: cfg.name, palette: cfg.palette });
    if (cfg.host) {
      this.roster = [{ ...this.me, name: this.me.name || 'P1' }];
      if (!cfg.room) this.start();
    }
  }

  private send(msg: {kind: string; to?: string; [key: string]: unknown}) {
    if (this.cfg.room && !this.closed)
      this.sendPacket(
        JSON.stringify({ from: this.me.id, ...msg }, (_, v) =>
          typeof v === 'number' ? Math.round(v * 1000) / 1000 : v,
        ),
        msg.kind,
        msg.to,
      );
  }

  private loadPlayers() {
    const [host, ...guests] = this.roster;
    this.index = this.roster.findIndex((p) => p.id === this.me.id);
    this.game.startMatch(AVATAR_PALETTES[host.palette], host.name, guests);
    this.status = 'playing';
    this.target = [];
    this.reviews = this.roster.map(() => []);
    this.eliminated.clear();
    this.paused = false;
    this.queued = blank();
    this.lastControl = '';
    this.lastSent = -Infinity;
  }

  start() {
    if (!this.cfg.host || (this.cfg.room && this.roster.length < 2)) return;
    this.gameId++;
    this.loadPlayers();
  }

  lobby() {
    if (!this.cfg.host) return;
    this.roster = this.roster.filter(
      (p, i) => i === 0 || performance.now() - (this.lastSeen.get(p.id) ?? 0) < 7500,
    );
    this.status = 'waiting';
    this.lastPing = -Infinity;
  }

  leave() {
    this.send({ kind: 'leave' });
    this.closed = true;
  }
  offline() {
    if (this.cfg.room) this.status = 'offline';
  }

  connected() {
    this.lastHost = performance.now();
    this.lastPing = -Infinity;
  }

  dropPeer(id: string) {
    const i = this.roster.findIndex((p) => p.id === id);
    if (!this.cfg.host || i <= 0) return;
    this.lastSeen.delete(id);
    this.lastInput.delete(id);
    if (!this.playing) this.roster.splice(i, 1);
    else this.game.control(i, blank());
    this.lastPing = -Infinity;
  }

  receive(data: string, peerId?: string) {
    if (!this.cfg.room || this.closed || !['playing', 'waiting'].includes(this.status)) return;
    try {
      const m = JSON.parse(data);
      if (!m || !/^[a-f0-9]{24}$/.test(m.from) || m.from === this.me.id ||
          (peerId !== undefined && peerId !== m.from)) return;
      const now = performance.now();
      if (this.cfg.host) {
        const i = this.roster.findIndex((p) => p.id === m.from);
        if (m.kind === 'hello') {
          const player = member(m.player);
          if (player.id !== m.from) return;
          if (i < 0) {
            if (this.playing || this.roster.length >= TOTAL_PLAYERS) {
              this.send({ kind: 'reject', to: m.from, reason: this.playing ? 'started' : 'full' });
              return;
            }
            this.roster.push({ ...player, name: player.name || 'P' + (this.roster.length + 1) });
            this.lastPing = -Infinity;
          }
          this.lastSeen.set(m.from, now);
        } else if (i > 0 && m.kind === 'control' && this.playing && m.game === this.gameId) {
          this.lastSeen.set(m.from, now);
          this.lastInput.set(m.from, now);
          if (!this.paused && this.game.screen === 'playing') this.game.control(i, input(m.keys));
        } else if (i > 0 && m.kind === 'leave') {
          this.dropPeer(m.from);
          return 'left';
        }
        return;
      }
      if (this.owner && m.from !== this.owner) return;
      if (m.kind === 'reject' && m.to === this.me.id) {
        this.status = m.reason === 'full' ? 'full' : 'started';
        return;
      }
      if (m.kind === 'leave' && m.from === this.owner) {
        this.status = 'closed';
        return;
      }
      if (!['lobby', 'frame'].includes(m.kind) || !Array.isArray(m.roster) || m.roster.length > TOTAL_PLAYERS) return;
      const list: Member[] = m.roster.map(member);
      if (new Set(list.map((p) => p.id)).size !== list.length) return;
      if (list[0]?.id !== m.from || !list.some((p) => p.id === this.me.id)) return;
      if (!Number.isSafeInteger(m.seq) || m.seq <= this.received) return;
      this.received = m.seq;
      this.owner = m.from;
      this.lastHost = now;
      this.roster = list;
      if (m.kind === 'lobby') {
        this.status = 'waiting';
        this.hostPaused = false;
        this.paused = false;
      } else {
        if (!this.playing || m.game !== this.gameId) {
          this.gameId = m.game;
          this.loadPlayers();
        }
        this.hostPaused = !!m.paused;
        this.apply(m.world);
      }
    } catch {
      /* Ignore malformed or incompatible packets. */
    }
  }

  private review() {
    const g = this.game;
    this.roster.forEach((_, i) => {
      const p = g.players[i];
      if (
        this.eliminated.has(i) ||
        this.reviews[i].length !== g.round - 1 ||
        (p.alive && g.screen === 'playing')
      )
        return;
      if (!p.alive) this.eliminated.add(i);
      const n = g.getAliveCount();
      const best = Math.max(...p.spins);
      const a =
        g.round === 1
          ? buildRound1Analisis(g.bridges, p.chosenBridge, n, TOTAL_PLAYERS)
          : g.round === 2
            ? buildRound2Analisis(g.zones, p.chosenZone, n, TOTAL_PLAYERS)
            : buildRound3Analisis(g.machines, best > 0 ? p.spins.indexOf(best) : -1, n, TOTAL_PLAYERS);
      this.reviews[i].push({ round: g.round, items: a.items });
    });
  }

  private snapshot() {
    const g = this.game;
    return {
      screen: g.screen,
      round: g.round,
      subPhase: g.subPhase,
      timer: g.timer,
      subPhaseTimer: g.subPhaseTimer,
      analisisTimer: g.analisisTimer,
      worldTime: g.worldTime,
      bridges: g.bridges,
      zones: g.zones,
      machines: g.machines,
      laserBeams: g.laserBeams,
      drops: g.drops,
      floatingTexts: g.floatingTexts,
      reviews: g.screen === 'playing' ? null : this.reviews,
      players: g.players.map((p) => fields.map((f) => p[f])),
    };
  }

  private apply(w: ReturnType<Match['snapshot']>) {
    const g = this.game;
    if (
      !w ||
      ![1, 2, 3].includes(w.round) ||
      !['playing', 'analisis', 'gameover'].includes(w.screen) ||
      w.players.length !== TOTAL_PLAYERS ||
      !w.players.every((row) => Array.isArray(row) && row.length === fields.length) ||
      ![w.bridges, w.zones, w.machines, w.laserBeams, w.drops, w.floatingTexts].every(Array.isArray)
    )
      return;
    const sameRound = g.round === w.round && this.target.length > 0;
    if (w.reviews) this.reviews = w.reviews;
    if (g.round !== w.round) arcadeAudio.roundStart();
    if (this.local.alive && !w.players[this.index][fields.indexOf('alive')]) arcadeAudio.eliminationSound();
    if (this.local.crowns < Number(w.players[this.index][fields.indexOf('crowns')]))
      arcadeAudio.crownCollect(true);
    if (!this.local.shieldActive && w.players[this.index][fields.indexOf('shieldActive')])
      arcadeAudio.shieldActivate();
    g.round = w.round;
    g.screen = w.screen;
    g.subPhase = w.subPhase;
    g.timer = w.timer;
    g.subPhaseTimer = w.subPhaseTimer;
    g.analisisTimer = w.analisisTimer;
    g.worldTime = w.worldTime;
    g.bridges = w.bridges;
    g.zones = w.zones;
    g.machines = w.machines;
    g.laserBeams = w.laserBeams;
    g.drops = w.drops;
    g.floatingTexts = w.floatingTexts;
    this.target = w.players.map((row, i) => {
      const p = g.players[i];
      fields.forEach((key, j) => {
        if (!sameRound || j >= 3) Object.assign(p, { [key]: row[j] });
      });
      return row.slice(0, 3) as number[];
    });
  }

  private smooth(dt: number) {
    const blend = 1 - Math.exp(-26 * dt);
    this.target.forEach(([x, y, z], i) => {
      const p = this.game.players[i];
      p.x += (x - p.x) * blend;
      p.y += (y - p.y) * blend;
      p.z += (z - p.z) * blend;
    });
  }

  tick(now: number, dt: number, controls: InputState) {
    if (this.closed || (!this.playing && this.status !== 'waiting')) return;
    const g = this.game;
    if (!this.cfg.host) {
      if (now - this.lastHost > 9500) {
        this.status = this.owner ? 'offline' : 'missing';
        return;
      }
      if (now - this.lastPing > 1300) {
        this.send({ kind: 'hello', player: this.me });
        this.lastPing = now;
      }
      if (!this.playing) return;
      this.smooth(dt);
      const k = this.queued;
      k.moveX = controls.moveX;
      k.moveY = controls.moveY;
      k.jumpPressed ||= controls.jumpPressed;
      k.shieldPressed ||= controls.shieldPressed;
      k.dashPressed ||= controls.dashPressed;
      const state = JSON.stringify(k);
      if (
        now - this.lastSent >= 85 &&
        (state !== this.lastControl ||
          now - this.lastSent > 350 ||
          k.dashPressed ||
          k.shieldPressed ||
          k.jumpPressed)
      ) {
        this.send({ kind: 'control', game: this.gameId, keys: k });
        this.lastControl = state;
        this.lastSent = now;
        this.queued = blank();
      }
      return;
    }

    if (!this.playing) {
      if (now - this.lastPing > 850) {
        this.roster = this.roster.filter(
          (p, i) => i === 0 || now - (this.lastSeen.get(p.id) ?? -Infinity) < 7500,
        );
        this.send({ kind: 'lobby', roster: this.roster, seq: ++this.serial });
        this.lastPing = now;
      }
      return;
    }
    if (!this.paused && g.screen !== 'gameover') {
      this.roster.forEach((p, i) => {
        if (i > 0 && now - (this.lastInput.get(p.id) ?? 0) > 700) g.control(i, blank());
      });
      if (g.screen === 'playing') g.setInput(controls);
      const steps = Math.max(1, Math.ceil(dt / 0.025));
      for (let i = 0; i < steps; i++) g.update(dt / steps);
      this.review();
      // Only the host simulates the finish. Peers receive the same final frame.
      g.finishBotRounds();
    }
    if (this.cfg.room && now - this.lastSent >= (this.paused || g.screen === 'gameover' ? 650 : 100)) {
      this.send({
        kind: 'frame',
        seq: ++this.serial,
        game: this.gameId,
        roster: this.roster,
        paused: this.paused,
        world: this.snapshot(),
      });
      this.lastSent = now;
    }
  }
}
