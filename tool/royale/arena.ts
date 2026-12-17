import css from './arena.css';
import qrcode from 'qrcode-generator';
import { blank, Match, Config } from './match';
import { arcadeAudio } from './audio';
import { ZonPeluangRenderer } from './renderer';
import { translate } from './labels';
import { getMachineExperimentalRate } from './mathGenerators';
import { AVATAR_PALETTES, TOTAL_PLAYERS } from './constants';
import { RoyaleRoom } from './room';

const paths = {
  qr: 'M3 3h6v6H3z M15 3h6v6h-6z M3 15h6v6H3z M14 14h3v3h-3z M21 14v3 M14 21h3 M21 21h.1',
  pause: 'M8 5v14M16 5v14',
  sound: 'M3 9h4l5-4v14l-5-4H3z M16 8q4 4 0 8M19 5q7 7 0 14',
  mute: 'M3 9h4l5-4v14l-5-4H3z M16 9l6 6m0-6-6 6',
  dash: 'M5 5l7 7-7 7m8-14 7 7-7 7',
  jump: 'M5 11l7-7 7 7m-7-7v15M5 20h14',
  shield: 'M12 2l9 4v5q-1 8-9 11-8-3-9-11V6z M8 12l3 3 5-6',
  clock: 'M12 3a9 9 0 1 0 .01 0 M12 7v5l3 2',
  people: 'M9 4a4 4 0 1 0 .1 0M2 20q0-6 7-6t7 6M16 4q6 3 0 7m2 4q4 0 4 5',
  crown: 'M3 6l5 4 4-7 4 7 5-4-2 12H5z M6 21h12',
  replay: 'M3 11a9 9 0 1 1 3 8M3 4v7h7',
  back: 'M10 5l-7 7 7 7M3 12h18',
};
const icon = (key: keyof typeof paths) =>
  `<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${paths[key]}"/></svg>`;
const esc = (s: unknown) =>
  String(s)
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
const button = (act: string, label: string, cls = '') =>
  `<button data-act="${act}" class="${cls}">${label}</button>`;
const star = `<svg aria-hidden="true" viewBox="0 0 50 48">
  <path fill="#ffbf19" stroke="#9c4907" stroke-width="4" stroke-linejoin="round" d="M25 3 32 17 48 19 36 30 39 45 25 38 11 45 14 30 2 19 18 17Z"/>
  <path fill="#fff5a1" d="M25 3 25 26 18 17 2 19 14 30 25 26 32 17Z"/>
  <path fill="#ff9014" d="M25 26 48 19 36 30 39 45 25 38 11 45Z"/>
  <path fill="#ffda32" d="M25 26 36 30 39 45Z"/>
  <path fill="none" stroke="#ffed80" stroke-width="2" stroke-linejoin="round" d="M25 3 32 17 48 19 36 30 39 45 25 38 11 45 14 30 2 19 18 17Z"/>
</svg>`;
const set = (el: HTMLElement, html: string) => {
  if (el.dataset.last !== html) {
    el.innerHTML = html;
    el.dataset.last = html;
  }
};
const moves = ['KeyW', 'KeyA', 'KeyS', 'KeyD', 'ArrowUp', 'ArrowLeft', 'ArrowDown', 'ArrowRight'];
const actions: Record<string, string> = {
  Space: 'dash',
  ShiftLeft: 'jump',
  ShiftRight: 'jump',
  KeyJ: 'jump',
  KeyE: 'shield',
};

class Arena extends HTMLElement {
  private root = this.attachShadow({ mode: 'open' });
  private cfg!: Config;
  private match!: Match;
  private room?: RoyaleRoom;
  private painter!: ZonPeluangRenderer;
  private canvas!: HTMLCanvasElement;
  private ctx!: CanvasRenderingContext2D;
  private listener!: AbortController;
  private frame = 0;
  private previous = 0;
  private lastHUD = -Infinity;
  private lastDialog = '';
  private dialogMode = '';
  private qrOpen = false;
  private qrStatus: 'idle' | 'pending' | 'ready' | 'expired' | 'failed' = 'idle';
  private qrUntil = 0;
  private qrSvg = '';
  private keys = new Set<string>();
  private joy = { x: 0, y: 0 };
  private pointer = -1;
  private target?: { x: number; y: number };
  private controls = blank();
  private dim = { w: 0, h: 0, dpr: 0 };
  private get el() {
    return (s: string) => this.root.querySelector<HTMLElement>(s)!;
  }
  private t = (ms: string, en: string) => (this.cfg.english ? en : ms);

  connectedCallback() {
    if (this.frame || !this.hasAttribute('config')) return;
    this.cfg = JSON.parse(this.getAttribute('config')!);
    const { english, reduce, sound, dark, contrast, accent } = this.cfg;
    this.listener = new AbortController();
    const { signal } = this.listener;
    this.lang = english ? 'en' : 'ms';
    this.toggleAttribute('dark', dark);
    this.toggleAttribute('contrast', !!contrast);
    this.toggleAttribute('reduce', !!reduce);
    this.style.setProperty('--accent', accent);
    arcadeAudio.setMuted(!sound);
    this.painter = new ZonPeluangRenderer(english, reduce, dark, accent);
    this.match = new Match(this.cfg,
      (data, kind, to) => this.room?.send(data, kind, to),
      this.getAttribute('peer-id') ?? undefined,
    );
    if (this.cfg.room) {
      this.room = new RoyaleRoom(this.match, (data) =>
        this.dispatchEvent(new CustomEvent('royale-signal-out', { detail: data })),
      );
      this.addEventListener('royale-signal-in', (e) => {
        void this.room?.receive((e as CustomEvent<string>).detail);
      }, { signal });
      this.addEventListener('royale-signal-error', () => this.room?.signalError(), { signal });
      this.room.start();
    }
    this.addEventListener('royale-qr-ready', (e) => {
      if (this.qrStatus !== 'pending') return;
      const value = (e as CustomEvent<string>).detail;
      if (!/^[a-f0-9]{32}\.\d{13}$/.test(value)) {
        this.qrStatus = 'failed';
        return;
      }
      const url = new URL(document.baseURI);
      url.search = '';
      url.hash = '/royale?invite=' + value;
      const qr = qrcode(0, 'M');
      qr.addData(url.href);
      qr.make();
      this.qrSvg = qr.createSvgTag({ scalable: true });
      this.qrUntil = Number(value.split('.')[1]);
      this.qrStatus = 'ready';
    }, { signal });
    const t = this.t;
    this.root.innerHTML = `<style>${css}</style>
      <main>
        <header>
          <div class="logo"><img src="assets/assets/art/logo.png" alt="" width="36" height="36"><strong>Math<span>HUB</span></strong></div>
          <div class="game-name">Zon Peluang Royale</div><div class="spacer"></div>
          <span id="alive"></span><b id="time"></b>
          <button class="square" id="audio" data-act="sound"></button>
          <button class="square" aria-label="${t('Menu permainan', 'Game menu')}" data-act="pause">${icon('pause')}</button>
        </header>
        <section class="mission paper">
          <div class="titles"><small id="round"></small><strong id="title"></strong></div>
          <div id="steps"><i></i><i></i><i></i></div>
          <p id="guide"></p>
          <div id="leaders"></div>
        </section>
        <aside class="probability paper"><h3 id="subject"></h3><div id="odds"></div></aside>
        <canvas aria-label="Zon Peluang Royale"></canvas>
        <footer>
          <div class="move paper">
            <div id="stick" aria-label="${t('Kayu bedik', 'Joystick')}"><i></i></div>
            <div class="keys"><b>${t('Gerak', 'Move')}</b><span>W A S D</span><span>← ↑ ↓ →</span></div>
          </div>
          <div class="skills paper"><h3>${t('Tindakan', 'Actions')}</h3>
            ${button('shield', icon('shield') + '<span>' + t('Perisai', 'Shield') + '</span><kbd id="charge"></kbd>', 'skill')}
            ${button('jump', icon('jump') + '<span>' + t('Lompat', 'Jump') + '</span><kbd>Shift</kbd>', 'skill')}
            ${button('dash', icon('dash') + '<span>' + t('Pecut', 'Dash') + '</span><kbd id="boost"></kbd>', 'skill')}
          </div>
        </footer>
      </main>
      <div id="shade" hidden><article role="dialog" aria-modal="true" tabindex="-1"></article></div>`;
    this.canvas = this.el('canvas') as HTMLCanvasElement;
    this.ctx = this.canvas.getContext('2d')!;
    this.root.addEventListener(
      'click',
      (event) => {
        const act = (event.target as Element).closest<HTMLButtonElement>('[data-act]')?.dataset.act;
        if (act) this.action(act);
      },
      { signal },
    );
    window.addEventListener('keydown', this.key, { signal, capture: true });
    window.addEventListener('keyup', this.key, { signal, capture: true });
    const clear = () => {
      this.reset();
      if (!this.cfg.room && this.canPlay()) this.match.paused = true;
    };
    window.addEventListener('blur', clear, { signal });
    document.addEventListener(
      'visibilitychange',
      () => {
        if (document.hidden) {
          clear();
          if (this.cfg.room && this.cfg.host && this.match.playing) this.match.paused = true;
        }
      },
      { signal },
    );
    for (const surface of [this.el('#stick'), this.canvas]) {
      surface.addEventListener(
        'pointerdown',
        (e) => {
          if (!this.canPlay() || this.pointer >= 0) return;
          surface.setPointerCapture(e.pointerId);
          this.pointer = e.pointerId;
          this.move(e);
        },
        { signal },
      );
      surface.addEventListener('pointermove', this.move, { signal });
      surface.addEventListener(
        'lostpointercapture',
        (e) => {
          if (e.pointerId === this.pointer) this.release();
        },
        { signal },
      );
    }
    // Browsers suspend animation frames in a background tab. Keep the
    // waiting room alive while the host switches apps to share the code.
    if (this.cfg.room) {
      const pulse = setInterval(() => {
        if (document.hidden && (this.cfg.host || this.room?.connected)) {
          this.match.tick(performance.now(), 0, blank());
        }
      }, 1000);
      signal.addEventListener('abort', () => clearInterval(pulse));
    }
    this.audioLabel();
    this.previous = performance.now();
    this.frame = requestAnimationFrame(this.tick);
  }

  disconnectedCallback() {
    this.closeInvite();
    cancelAnimationFrame(this.frame);
    this.frame = 0;
    this.listener?.abort();
    this.match?.leave();
    this.room?.close();
    this.room = undefined;
    arcadeAudio.dispose();
  }

  private audioLabel() {
    const muted = arcadeAudio.isMuted();
    const b = this.el('#audio');
    b.innerHTML = icon(muted ? 'mute' : 'sound');
    b.setAttribute(
      'aria-label',
      muted ? this.t('Hidupkan bunyi', 'Turn sound on') : this.t('Matikan bunyi', 'Mute'),
    );
  }

  private canPlay() {
    const m = this.match;
    return m.playing && m.game.screen === 'playing' && !m.stopped && !m.watching;
  }
  private release() {
    this.joy = { x: 0, y: 0 };
    this.pointer = -1;
    this.el('#stick i').style.transform = '';
    this.target = undefined;
  }
  private reset() {
    this.keys.clear();
    this.release();
    this.controls = blank();
  }
  private move = (e: PointerEvent) => {
    if (this.pointer !== e.pointerId || !this.canPlay()) return;
    const r = (e.currentTarget as HTMLElement).getBoundingClientRect();
    const x = e.clientX - r.left - r.width / 2,
      y = e.clientY - r.top - r.height / 2;
    if (e.currentTarget === this.canvas) {
      const scale = Math.min(r.width / 1050, r.height / 750);
      this.target = { x: 620 + x / scale, y: this.painter.worldY(y / scale) };
    } else {
      const radius = r.width * 0.32,
        ratio = Math.max(radius, Math.hypot(x, y));
      this.joy = { x: x / ratio, y: y / ratio };
      this.el('#stick i').style.transform = `translate(${this.joy.x * radius}px,${this.joy.y * radius}px)`;
    }
  };
  private key = (e: KeyboardEvent) => {
    if (e.metaKey || e.ctrlKey || e.altKey) return;
    const down = e.type === 'keydown';
    if (e.code === 'Escape' || e.code === 'KeyP') {
      if (down && !e.repeat) this.action(this.qrOpen ? 'qr-back' : 'pause');
      e.preventDefault();
      e.stopImmediatePropagation();
      return;
    }
    if (!down) this.keys.delete(e.code);
    if (!this.canPlay() || (!moves.includes(e.code) && !actions[e.code])) return;
    e.preventDefault();
    e.stopImmediatePropagation();
    if (down) {
      this.keys.add(e.code);
      if (!e.repeat && actions[e.code]) this.action(actions[e.code]);
    }
  };
  private closeInvite() {
    if (this.qrStatus !== 'idle') this.dispatchEvent(new Event('royale-qr-close'));
    this.qrOpen = false;
    this.qrStatus = 'idle';
    this.qrSvg = '';
  }
  private action(act: string) {
    const m = this.match;
    if (act === 'exit') {
      this.closeInvite();
      m.leave();
      this.dispatchEvent(new Event('royale-exit'));
    } else if (act === 'qr' && this.cfg.host && this.cfg.room && m.status === 'waiting') {
      this.qrOpen = true;
      if (this.qrStatus !== 'ready' && this.qrStatus !== 'pending') {
        this.qrStatus = 'pending';
        this.dispatchEvent(new Event('royale-qr-open'));
      }
      this.el('article').scrollTop = 0;
    } else if (act === 'qr-back') {
      this.qrOpen = false;
      this.el('article').scrollTop = 0;
    } else if (act === 'copy') {
      navigator.clipboard
        ?.writeText(this.cfg.room)
        .then(() => {
          const b = this.el('[data-act=copy]');
          if (b) b.textContent = this.t('Disalin', 'Copied');
        })
        .catch(() => this.el('code')?.focus());
    } else if (act === 'sound') {
      arcadeAudio.toggleMute();
      this.audioLabel();
    } else if (act === 'start') {
      this.closeInvite();
      this.reset();
      m.start();
    } else if (act === 'lobby') {
      this.reset();
      m.lobby();
    } else if (act === 'next' && this.cfg.host && !this.cfg.room) m.game.skipAnalisis();
    else if (act === 'pause' && m.playing && m.game.screen !== 'gameover' && !m.waitingForHost) {
      this.reset();
      m.paused = !m.paused;
    } else if (this.canPlay()) {
      if (act === 'dash') this.controls.dashPressed = true;
      if (act === 'jump') this.controls.jumpPressed = true;
      if (act === 'shield') this.controls.shieldPressed = true;
    }
    this.lastHUD = -Infinity;
  }

  private tick = (now: number) => {
    const m = this.match,
      g = m.game;
    const dt = Math.max(0, Math.min(0.16, (now - this.previous) / 1000));
    this.previous = now;
    if (this.canPlay()) {
      const has = (a: string, b: string) => Number(this.keys.has(a) || this.keys.has(b));
      let x = this.joy.x + has('KeyD', 'ArrowRight') - has('KeyA', 'ArrowLeft');
      let y = this.joy.y + has('KeyS', 'ArrowDown') - has('KeyW', 'ArrowUp');
      if (this.target) {
        const dx = this.target.x - m.local.x,
          dy = this.target.y - m.local.y;
        const len = Math.max(70, Math.hypot(dx, dy));
        x = dx / len;
        y = dy / len;
      }
      this.controls.moveX = x;
      this.controls.moveY = y;
    }
    if (this.cfg.host || this.room?.connected) m.tick(now, dt, this.controls);
    this.controls = blank();
    const mode = !m.playing ? m.status : m.waitingForHost ? 'hold' : m.paused ? 'pause' : g.screen;
    if (now - this.lastHUD > 75 || this.dialogMode !== mode) {
      this.lastHUD = now;
      if (m.playing && mode !== 'gameover') this.hud();
      this.dialog(mode);
    }
    if (m.playing) {
      const w = this.canvas.clientWidth,
        h = this.canvas.clientHeight,
        dpr = Math.min(2, window.devicePixelRatio || 1);
      const resized = w !== this.dim.w || h !== this.dim.h || dpr !== this.dim.dpr;
      if (resized) {
        this.dim = { w, h, dpr };
        const boardHeight = 700 * Math.min(w / 1050, h / 750);
        const inset = Math.max(16, Math.min((h - boardHeight) / 2, (h - 560) / 2));
        this.style.setProperty('--board-inset', inset + 'px');
        this.canvas.width = Math.round(w * dpr);
        this.canvas.height = Math.round(h * dpr);
        this.ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      }
      if (w && h && (resized || mode === 'playing')) {
        this.painter.localId = m.local.id;
        this.painter.render(this.ctx, g, w, h);
      }
    }
    this.frame = requestAnimationFrame(this.tick);
  };

  private get roundName() {
    const t = this.t;
    return [
      '',
      t('Jambatan Bom', 'Bomb Bridge'),
      t('Zon Laser', 'Laser Zones'),
      t('Gacha Royale', 'Royale Gacha'),
    ][this.match.game.round];
  }
  private hud() {
    const m = this.match,
      g = m.game,
      p = m.local,
      t = this.t;
    const intro = g.subPhase === 'intro';
    const phone = window.matchMedia('(max-width:600px) and (orientation:portrait)').matches;
    this.el('#round').textContent = phone ? g.round + '/3' : t('Pusingan ', 'Round ') + g.round + ' / 3';
    this.el('#title').textContent = this.roundName;
    this.el('#subject').textContent = [
      '',
      t('Peluang selamat', 'Chance of safety'),
      t('Risiko laser', 'Laser risk'),
      t('Mahkota / Putaran', 'Crowns / Spins'),
    ][g.round];
    this.el('#steps').className = 'step' + g.round;
    set(this.el('#alive'), icon('people') + g.getAliveCount() + '<small>/20</small>');
    const time = this.el('#time');
    time.classList.toggle('urgent', g.timer <= 5);
    set(time, icon('clock') + Math.ceil(g.timer) + 's');
    const compact = this.canvas.clientWidth < 540;
    const guide = m.watching
      ? t('Anda tersingkir. Tonton kawan anda.', 'Eliminated. Watch your friends play.')
      : g.subPhase === 'resolving'
        ? g.round === 2
          ? t('Laser sedang mengimbas…', 'Scanning for lasers…')
          : t('Pusingan tamat', 'Round complete')
        : g.round === 1
          ? p.finishedRound1
            ? t('Anda berjaya menyeberang!', 'You made it across!')
            : compact
              ? t('Lari ke laluan paling selamat.', 'Take the safest lane.')
              : t(
                  'Bandingkan pecahan. Lari ke atas melalui laluan paling selamat.',
                  'Compare the fractions. Run up the safest lane.',
                )
          : g.round === 2
            ? compact
              ? t('Cari risiko laser terendah.', 'Find the lowest laser risk.')
              : t(
                  'Pilih risiko laser terendah. P(selamat) = 1 − P(laser).',
                  'Choose the lowest laser risk. P(safe) = 1 − P(laser).',
                )
            : compact
              ? t('Pijak pad untuk kutip mahkota.', 'Stand on a pad to win crowns.')
              : t(
                  'Berdiri di atas pad. Kumpulkan mahkota terbanyak!',
                  'Stand on a pad. Collect the most crowns!',
                );
    const countdown = t('Sedia ', 'Ready ') + Math.ceil(g.subPhaseTimer);
    const shortGuide = m.watching
      ? t('Menonton', 'Watching')
      : g.subPhase === 'resolving'
        ? t('Masa tamat', 'Time up')
        : intro
          ? countdown
          : g.round === 1
            ? p.finishedRound1
              ? t('Berjaya!', 'Qualified!')
              : t('Cari laluan selamat', 'Find the safest lane')
            : g.round === 2
              ? t('Risiko terendah', 'Lowest risk')
              : t('Pijak pad', 'Stand on a pad');
    this.el('#guide').textContent = phone ? shortGuide : (intro ? countdown + '   ·   ' : '') + guide;
    const slot = (s: string, v: string, i: number) =>
      `<div class="lane lane-${g.round}-${i}"><i></i><span>${esc(s)}</span> <b>${esc(v)}</b></div>`;
    const odds = this.el('#odds');
    if (g.round === 1)
      set(
        odds,
        g.bridges
          .map((b, i) =>
            slot(
              [t('Kiri', 'Left'), t('Tengah', 'Middle'), t('Kanan', 'Right')][i],
              b.safeCount + '/' + b.totalCount,
              i,
            ),
          )
          .join(''),
      );
    if (g.round === 2)
      set(
        odds,
        g.zones
          .map((z, i) =>
            slot(
              [t('Biru', 'Blue'), t('Merah', 'Red'), t('Kuning', 'Yellow'), t('Hijau', 'Green')][i],
              z.laserNum + '/' + z.laserDen,
              i,
            ),
          )
          .join(''),
      );
    if (g.round === 3)
      set(
        odds,
        g.machines
          .map((machine, i) => {
            const s = getMachineExperimentalRate(machine);
            return slot(t('Mesin ', 'Machine ') + ['A', 'B', 'C'][i], s.crowns + '/' + s.total, i);
          })
          .join(''),
      );
    const leaders = this.el('#leaders');
    leaders.hidden = g.round !== 3;
    if (g.round === 3) {
      set(
        leaders,
        icon('crown') +
          '<b>' +
          t('Anda ', 'You ') +
          Number(p.crowns) +
          '</b>' +
          g
            .getRound3Ranking()
            .slice(0, 3)
            .map((v, i) => `<span>${i + 1}. ${esc(v.name)} · ${Number(v.crowns)}</span>`)
            .join(''),
      );
    }
    const shield = this.el('[data-act=shield]') as HTMLButtonElement;
    shield.disabled = intro || !this.canPlay() || !p.shieldCharges;
    shield.classList.toggle('active', p.shieldActive);
    this.el('#charge').textContent = p.shieldActive
      ? Math.ceil(p.shieldTimer) + 's'
      : p.shieldCharges
        ? 'E · 1'
        : '0';
    (this.el('[data-act=dash]') as HTMLButtonElement).disabled =
      intro || !this.canPlay() || p.dashCooldown > 0;
    this.el('#boost').textContent =
      p.dashCooldown > 0 ? p.dashCooldown.toFixed(1) + 's' : t('Ruang', 'Space');
    (this.el('[data-act=jump]') as HTMLButtonElement).disabled = !this.canPlay();
  }

  private awards(why: string) {
    const m = this.match, t = this.t;
    const players = m.game.getFinalRanking();
    const place = players.indexOf(m.local) + 1;
    const champion = players[0].alive;
    const portrait = (p: typeof m.local) =>
      `<img alt="" src="assets/assets/art/royale_${AVATAR_PALETTES.indexOf(p.palette)}.png">`;
    const score = (p: typeof m.local) =>
      `<span class="score">${icon('crown')}${Number(p.crowns)}</span>`;
    const podium = players.slice(0, 3).map((p, i) =>
      `<div class="place place-${i + 1}">
        <div class="runner">${i === 0 && champion ? icon('crown') : ''}${portrait(p)}</div>
        <div class="step"><b>${i + 1}</b><bdi${p.name.length > 7 ? ' class="long"' : ''}>${esc(p.name)}</bdi>${score(p)}</div>
      </div>`,
    ).join('');
    const rows = players.map((p, i) => {
      const me = p === m.local;
      const badge = me ? t('Anda', 'You') : p.isHuman ? t('Rakan', 'Friend') : 'AI';
      const label = me && p.name === badge ? '' : badge;
      return `<li${me ? ' aria-current="true"' : ''}>
        <b>${i + 1}</b>${portrait(p)}<bdi>${esc(p.name)}</bdi><span class="tag">${label}</span>${score(p)}
      </li>`;
    }).join('');
    const title = champion ? t('Juara Royale', 'Royale Champion') : t('Kedudukan akhir', 'Final standings');
    const board = `<section class="board">
        <h2>${t('Papan kedudukan', 'Leaderboard')}<span>${t('Mahkota', 'Crowns')}</span></h2>
        <ol tabindex="0" aria-label="${t('Kedudukan semua pemain', 'All player rankings')}">${rows}</ol>
      </section>`;
    const stage = `<div class="ceremony">
          <div class="stars" aria-hidden="true">${star.repeat(3)}</div>
          <h1 id="award-title"><span>${title}</span></h1>
          <div class="podium">${podium}</div>
        </div>
        <div class="personal">
          <div><strong>${place === 1 && champion ? t('Anda juara!', 'You won!') : t('Kedudukan anda', 'Your place')}</strong>
          <span>#${place} <em>/ ${players.length}</em></span></div>
          <p>${esc(why)}</p>
        </div>`;
    return { stage, board };
  }

  private dialog(mode: string) {
    const m = this.match,
      g = m.game,
      t = this.t,
      online = !!this.cfg.room,
      host = this.cfg.host;
    const shade = this.el('#shade'),
      card = this.el('article');
    if (mode !== this.dialogMode) {
      if (mode !== 'waiting') this.closeInvite();
      this.reset();
      this.dialogMode = mode;
      this.lastDialog = '';
      shade.classList.toggle('results', mode === 'gameover');
      if (mode === 'gameover') card.setAttribute('aria-labelledby', 'award-title');
      else card.removeAttribute('aria-labelledby');
      shade.hidden = mode === 'playing';
      this.el('main').inert = !shade.hidden;
      this.el('main').style.visibility = m.playing ? 'visible' : 'hidden';
      if (!shade.hidden) card.scrollTop = 0;
    }
    // Results are final. Keep the user's scroll position and expanded review.
    if (shade.hidden || (mode === 'gameover' && this.lastDialog)) return;
    const exit = button('exit', (mode === 'gameover' ? icon('back') : '') + t('Kembali ke lobi', 'Back to lobby'));
    const heading = (k: string, h: string) => `<small>${esc(k)}</small><h1>${esc(h)}</h1>`;
    const actions = (s: string) => '<nav>' + s + '</nav>';
    let out = '';
    if (this.qrStatus === 'ready' && Date.now() >= this.qrUntil) {
      this.qrSvg = '';
      this.qrStatus = 'expired';
    }
    if (mode === 'waiting' && this.qrOpen) {
      out = heading('Zon Peluang Royale', t('Imbas untuk sertai bilik', 'Scan to join the room'));
      if (this.qrStatus === 'ready') {
        out += `<div class="qr" role="img" aria-label="${t('Kod QR bilik', 'Room QR code')}">${this.qrSvg}</div>
          <div class="qr-time">${icon('clock')}${t('Baki masa', 'Time left')} <b id="qr-time" role="timer"></b></div>
          <p>${t('Kod QR sah selama 2 minit.', 'This QR code is valid for 2 minutes.')}</p>`;
      } else if (this.qrStatus === 'pending') {
        out += '<p role="status">' + t('Menjana kod QR…', 'Generating QR code…') + '</p>';
      } else {
        out += '<p role="status">' + (this.qrStatus === 'expired'
          ? t('Kod QR sudah tamat tempoh.', 'This QR code has expired.')
          : t('Kod QR gagal dijana. Cuba lagi.', 'Could not create the QR code. Try again.')) + '</p>';
      }
      out += actions(button('qr-back', t('Kembali ke bilik', 'Back to room')) +
        (this.qrStatus === 'expired' || this.qrStatus === 'failed'
          ? button('qr', t('Jana semula', 'Regenerate'), 'primary') : ''));
    } else if (mode === 'waiting') {
      out =
        heading('Zon Peluang Royale', t('Bilik kawan', 'Friends room')) +
        `<div class="code"><div><small>${t('Kod bilik', 'Room code')}</small><code tabindex="0">${esc(this.cfg.room)}</code></div>
        <div class="share">${button('copy', t('Salin', 'Copy'))}${host ? button('qr', icon('qr') +
          (this.qrStatus === 'ready' ? t('Lihat kod QR', 'Show QR code') : t('Jana kod QR', 'Generate QR code'))) : ''}</div></div>`;
      if (!m.roster.length) out += '<p>' + t('Mencari bilik…', 'Finding room…') + '</p>';
      else {
        out += `<h3>${t('Pemain', 'Players')} · ${m.roster.length}/${TOTAL_PLAYERS}</h3>`;
        out += '<div class="roster" tabindex="0">' + m.roster
          .map(
            (p, i) =>
              `<div class="person"><img width="48" height="48" alt="" src="assets/assets/art/royale_${p.palette}.png"><strong>${esc(p.name)}</strong><span>${i === 0 ? t('Hos', 'Host') : p.id === m.me.id ? t('Anda', 'You') : t('Sedia', 'Ready')}</span></div>`,
          )
          .join('') + '</div>';
        out +=
          '<p>' +
          (host
            ? m.roster.length === TOTAL_PLAYERS
              ? t('Bilik penuh. Semua pemain ialah rakan.', 'Room full. All players are human.')
              : m.roster.length > 1
              ? t('AI akan mengisi tempat kosong.', 'AI will fill the empty slots.')
              : t(
                  'Kongsi kod ini dengan kawan. Perlu sekurang-kurangnya dua pemain.',
                  'Share this code with a friend. At least two players are needed.',
                )
            : t('Menunggu hos memulakan permainan…', 'Waiting for the host to start…')) +
          '</p>';
      }
      out += actions(
        exit +
          (host && m.roster.length > 1 ? button('start', t('Mula permainan', 'Start match'), 'primary') : ''),
      );
    } else if (mode === 'hold' || mode === 'pause') {
      out =
        heading(
          this.roundName,
          mode === 'hold'
            ? t('Hos menjeda permainan', 'Paused by host')
            : online && !host
              ? t('Permainan masih berjalan', 'Match still running')
              : t('Permainan dijeda', 'Game paused'),
        ) +
        '<p>' +
        t(
          'Gerak dengan anak panah, WASD atau kayu bedik. Tekan Ruang untuk memecut dan Shift untuk melompat.',
          'Move with the arrow keys, WASD or the joystick. Press Space to dash and Shift to jump.',
        ) +
        '</p><p>' +
        t(
          'Tekan E untuk mengaktifkan perisai sekali setiap permainan. Perisai bertahan 10 saat atau sehingga terkena satu serangan.',
          'Press E once per game for a shield. It lasts 10 seconds or until it blocks one hit.',
        ) +
        '</p>' +
        (online && host
          ? '<p>' + t('Jika hos keluar, bilik akan ditutup.', 'Leaving as host closes the room.') + '</p>'
          : '') +
        actions(exit + (mode === 'hold' ? '' : button('pause', t('Teruskan', 'Resume'), 'primary')));
    } else if (mode === 'gameover' || mode === 'analisis') {
      const done = mode === 'gameover',
        p = m.local;
      const results = m.reviews[m.index];
      const review = results.at(-1);
      let board = '';
      if (done) {
        const correct = results.filter((r) => r.items.some((i) => i.isBest && i.isPlayerChoice)).length;
        const why = p.alive
          ? t('Mahkota dikumpul', 'Crowns collected') + ' · ' + p.crowns
          : p.eliminationReason.startsWith('Terkena bom')
            ? t('Terkena bom di jambatan.', 'You hit a bomb on the bridge.')
            : p.eliminationReason.startsWith('Terkena laser')
              ? t('Terkena laser.', 'You were hit by a laser.')
              : t(
                  'Masa tamat sebelum anda sampai ke penamat.',
                  'Time ran out before you reached the finish.',
                );
        const awards = this.awards(why);
        board = awards.board;
        out = '<div class="result-body"><section class="result-left">' + awards.stage;
        if (review) out += `<details><summary>${t('Analisis', 'Review')} · ${t('Pilihan terbaik', 'Optimal choices')} ${correct}/${results.length}</summary>`;
      } else {
        out = heading(
          t('Analisis pusingan ', 'Round review ') + g.round,
          m.watching ? t('Mod penonton', 'Spectator mode') : this.roundName,
        );
      }
      if (review && (done || review.round === g.round)) {
        const final = review.round === 3;
        out +=
          '<h3>' +
          [
            '',
            t('Peluang selamat setiap langkah', 'Chance of safety per step'),
            t('Peluang selamat daripada laser', 'Chance of avoiding the laser'),
            t('Kekerapan mahkota', 'Observed crown frequency'),
          ][review.round] +
          '</h3>';
        out += review.items
          .map((item) => {
            const pct = Math.min(100, Math.max(0, Number(item.percent)));
            const formula = this.cfg.english
              ? item.formula.replace('Selamat', 'Safe').replace('Eksperimen', 'Observed')
              : item.formula;
            const note = final
              ? ' · ' +
                t('Teori ', 'Theory ') +
                Math.round(g.machines[review.items.indexOf(item)].trueCrownProb * 100) +
                '%'
              : '';
            return `<div class="stat"><div><strong>${esc(translate(item.label, this.cfg.english))}</strong>${item.isBest ? ' ★' : ''}${item.isPlayerChoice ? t(' · Anda', ' · You') : ''}</div>
            <b>${Math.round(pct * 10) / 10}%</b><div class="bar"><i style="width:${pct}%"></i></div><span>${esc(formula + note)}</span></div>`;
          })
          .join('');
        out +=
          '<p class="note">' +
          [
            '',
            t(
              '★ Bandingkan pecahan, bukan bilangan petak selamat sahaja.',
              '★ Compare the fractions to find the safest lane.',
            ),
            t(
              '★ Pilih risiko laser terendah untuk peluang selamat tertinggi.',
              '★ The lowest laser risk gives the highest chance of safety.',
            ),
            t(
              '★ Peluang teori tertinggi. Rekod putaran boleh berbeza daripada teori.',
              '★ Highest theoretical chance. Observed frequencies may differ.',
            ),
          ][review.round] +
          '</p>';
      }
      if (done) {
        if (review) out += '</details>';
        out += '</section>' + board + '</div>';
        out += actions(
          exit +
            (!online
              ? button('start', icon('replay') + t('Main lagi', 'Play again'), 'primary')
              : host
                ? button('lobby', t('Kembali ke bilik', 'Back to room'), 'primary')
                : ''),
        );
      } else
        out += actions(
          online
            ? '<b>' + t('Seterusnya', 'Next') + ' · <span id="count"></span></b>'
            : button('next', t('Teruskan', 'Continue') + ' · <span id="count"></span>', 'primary'),
        );
    } else {
      const message =
        mode === 'rtc'
          ? t('Tak dapat masuk ke bilik. Cuba lagi.', 'Could not join the room. Try again.')
          : mode === 'missing'
          ? t('Kod bilik tidak ditemui', 'Room code not found')
          : mode === 'started'
            ? t('Permainan sudah bermula', 'Game already started')
            : mode === 'full'
              ? t('Bilik sudah penuh', 'Room is full')
              : mode === 'closed'
                ? t('Hos telah menutup bilik', 'The host closed the room')
                : t('Sambungan terputus', 'Connection lost');
      out = heading('Zon Peluang Royale', message) + actions(exit);
    }
    if (this.lastDialog !== out) {
      const scroll = card.querySelector('.roster')?.scrollTop ?? 0;
      card.innerHTML = out;
      const list = card.querySelector('.roster');
      if (list) list.scrollTop = scroll;
      this.lastDialog = out;
      card.focus({ preventScroll: true });
    }
    const count = this.el('#count');
    if (count) count.textContent = Math.ceil(g.analisisTimer) + 's';
    const timer = this.el('#qr-time');
    if (timer) {
      const seconds = Math.max(0, Math.ceil((this.qrUntil - Date.now()) / 1000));
      const time = Math.floor(seconds / 60) + ':' + String(seconds % 60).padStart(2, '0');
      if (timer.textContent !== time) timer.textContent = time;
    }
  }
}

if (!customElements.get('mathhub-royale')) {
  const font = new FontFace('Royale Inter', 'url("assets/assets/fonts/Inter.ttf")', { weight: '100 900' });
  font
    .load()
    .then((face) => document.fonts.add(face))
    .catch(() => {});
  customElements.define('mathhub-royale', Arena);
}
