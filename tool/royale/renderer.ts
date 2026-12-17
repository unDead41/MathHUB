import { translate } from './labels';
import { ARENA_WIDTH, R2_ARENA_TOP } from './constants';
import { ZonPeluangEngine } from './engine';
import { getMachineExperimentalRate } from './mathGenerators';
import { BridgeData, GachaDrop, GachaMachineData, PlayerEntity } from './types';

export class ZonPeluangRenderer {
  public localId = 'human';
  private small = false;
  private extension = 0;
  // A tall arena uses more vertical space without stretching any sprites.
  // Map world and pointer positions through the same floor segments.
  private bridge = false;
  private get stretch() {
    return 1 + this.extension / 700;
  }
  private get scaleUp() {
    return 1 + Math.min(0.85, this.extension / 680);
  }
  private get trackTop() {
    return 262 + this.extension * 0.15;
  }
  private get trackEnd() {
    return 638 + this.extension * 0.78;
  }
  private boardY(y: number) {
    if (!this.bridge) return 91 + (y - 91) * this.stretch;
    if (y < 262) return 91 + ((y - 91) * (this.trackTop - 91)) / 171;
    if (y > 638) return this.trackEnd + ((y - 638) * (791 + this.extension - this.trackEnd)) / 153;
    return this.trackTop + ((y - 262) * (this.trackEnd - this.trackTop)) / 376;
  }
  worldY(offset: number) {
    const y = 438 + offset + this.extension / 2;
    if (!this.bridge) return 91 + (y - 91) / this.stretch;
    if (y < this.trackTop) return 91 + ((y - 91) * 171) / (this.trackTop - 91);
    if (y > this.trackEnd) return 638 + ((y - this.trackEnd) * 153) / (791 + this.extension - this.trackEnd);
    return 262 + ((y - this.trackTop) * 376) / (this.trackEnd - this.trackTop);
  }
  private tr(text: string) {
    return translate(text, this.english);
  }
  constructor(
    private english = false,
    private reduced = false,
    private dark = false,
    private accent = '#2456e6',
  ) {}

  public render(
    ctx: CanvasRenderingContext2D,
    engine: ZonPeluangEngine,
    viewWidth: number,
    viewHeight: number,
  ): void {
    ctx.save();

    ctx.clearRect(0, 0, viewWidth, viewHeight);

    // Responsive camera transform fitting arena cleanly on any screen with HUD breathing room
    const scaleX = viewWidth / 1050;
    const scaleY = viewHeight / 750;
    const baseScale = Math.min(scaleX, scaleY);
    const zoom = engine.screen === 'menu' ? baseScale * 1.04 : baseScale;

    let shakeX = 0;
    let shakeY = 0;
    if (!this.reduced && engine.shakeTime > 0) {
      const mag = 0.38 * engine.shakeIntensity * Math.min(1, engine.shakeTime * 3.5);
      shakeX = (Math.random() - 0.5) * 2 * mag;
      shakeY = (Math.random() - 0.5) * 2 * mag;
    }

    ctx.translate(viewWidth / 2 + shakeX, viewHeight / 2 + shakeY);
    ctx.scale(zoom, zoom);
    this.extension = zoom < 0.72 ? Math.min(820, Math.max(0, viewHeight / zoom - 750)) : 0;
    this.bridge = engine.round === 1;
    ctx.translate(-ARENA_WIDTH / 2, -438 - this.extension / 2);
    this.small = zoom < 0.72;

    // Round-specific arena floor
    if (engine.round === 1) {
      this.drawRound1Arena(ctx, engine);
    } else if (engine.round === 2) {
      this.drawRound2Arena(ctx, engine);
    } else {
      this.drawRound3Arena(ctx, engine);
    }

    // 3. Depth-sorted entities (players + Gacha machines + Gacha drops)
    this.drawEntitiesDepthSorted(ctx, engine);

    if (engine.round === 2) {
      ctx.save();
      ctx.translate(0, 91);
      ctx.scale(1, this.stretch);
      ctx.translate(0, -91);
      this.drawRound2Lasers(ctx, engine);
      ctx.restore();
    }

    // 5. Particles & floating comic callouts
    if (!this.reduced) this.drawParticles(ctx, engine);
    this.drawFloatingTexts(ctx, engine);

    ctx.restore();

    // 6. Fullscreen impact flash
    if (!this.reduced && engine.flashAlpha > 0.01) {
      ctx.save();
      ctx.globalAlpha = engine.flashAlpha * 0.5;
      ctx.fillStyle = engine.flashColor;
      ctx.fillRect(0, 0, viewWidth, viewHeight);
      ctx.restore();
    }
  }

  // MathHUB board. The playable bounds and collision coordinates come from
  // the original engine. All three rounds share the same surface and type.
  private get paper() {
    return this.dark ? '#172743' : '#ffffff';
  }
  private get ink() {
    return this.dark ? '#f2f6ff' : '#112348';
  }
  private get line() {
    return this.dark ? '#3b5173' : '#d9e3f4';
  }
  private get tracks() {
    return this.dark ? ['#8db3ff', '#61e1bc', '#c2a6ff'] : ['#255ae7', '#008566', '#7846d7'];
  }
  private box(
    g: CanvasRenderingContext2D,
    x: number,
    y: number,
    w: number,
    h: number,
    r: number,
    fill: string | CanvasGradient,
    edge?: string,
  ) {
    this.roundRect(g, x, y, w, h, r);
    g.fillStyle = fill;
    g.fill();
    if (edge) {
      g.strokeStyle = edge;
      g.lineWidth = 1.75;
      g.stroke();
    }
  }
  private text(
    g: CanvasRenderingContext2D,
    s: string,
    x: number,
    y: number,
    size: number,
    color = this.ink,
    weight = 700,
  ) {
    g.font = weight + ' ' + size + 'px "Royale Inter",system-ui,sans-serif';
    g.textAlign = 'center';
    g.textBaseline = 'middle';
    g.fillStyle = color;
    g.fillText(s, x, y);
  }
  private surface(g: CanvasRenderingContext2D) {
    g.save();
    g.shadowColor = this.dark ? '#00000040' : '#2747881a';
    g.shadowBlur = 16;
    g.shadowOffsetY = 6;
    this.box(g, 112, 91, 1016, 700 + this.extension, 32, this.paper, this.line);
    g.restore();
  }
  private drawRound1Arena(g: CanvasRenderingContext2D, engine: ZonPeluangEngine) {
    this.surface(g);
    this.bridgeBed(g);
    const lift = this.extension * 0.15;
    g.save();
    g.translate(0, lift * 0.23);
    // Finish banner and chequered end caps
    const banner = g.createLinearGradient(128, 108, 1084, 178);
    banner.addColorStop(0, this.dark ? '#263e75' : '#e9f1ff');
    banner.addColorStop(0.5, this.dark ? '#233968' : '#f6f9ff');
    banner.addColorStop(1, this.dark ? '#2e3f70' : '#e5edff');
    this.box(g, 130, 110, 980, 68, 20, banner);
    for (let side = 0; side < 2; side++) {
      for (let i = 0; i < 18; i++) {
        for (let row = 0; row < 4; row++) {
          if ((i + row) % 2) continue;
          const x = side ? 1088 - i * 14 : 138 + i * 14;
          this.box(g, x, 116 + row * 14, 14, 14, 2, this.accent + (i < 5 ? '38' : i < 11 ? '24' : '12'));
        }
      }
    }
    const pulse = this.reduced ? 0 : Math.sin(engine.worldTime * 2.9);
    this.drawCrownIcon(g, this.english ? 545 : 506, 143 + pulse * 2, 25 + lift * 0.04);
    for (const side of [-1, 1]) {
      this.shine(g, 620 + side * 183, 136, 9 + side * pulse * 2, '#ffc544');
      this.shine(g, 620 + side * 197, 153, 6 - side * pulse, '#ed9e2e');
    }
    this.text(g, this.english ? 'Finish' : 'Penamat', 652, 144, 32 + lift * 0.085, this.ink, 780);
    g.restore();
    // A common starting deck across all tracks.
    g.save();
    g.translate(0, this.trackEnd - 638);
    this.box(g, 130, 644, 980, 128 + this.extension * 0.22, 20, this.dark ? '#203556' : '#eef4ff');
    for (let x = 158; x < 1096; x += 24) this.box(g, x, 652, 14, 4, 2, this.accent + '52');
    g.restore();
    for (const b of engine.bridges) {
      const extraWidth = Math.min(66, this.extension * 0.18);
      const lane = {
        ...b,
        width: b.width + extraWidth,
        x: b.x - extraWidth / 2 + (b.id - 1) * extraWidth * 0.32,
      };
      const color = this.tracks[b.id],
        cx = lane.x + lane.width / 2;
      const heading = this.tr(b.label).replace('Laluan ', '').replace(' lane', '');
      this.box(g, lane.x, 188 + lift * 0.36, lane.width, 68 + lift * 0.59, 15, color + '11', color + '3a');
      const showCounts = this.small && lift > 52;
      this.text(
        g,
        heading,
        cx,
        this.small ? 222 + lift * 0.65 - (showCounts ? 19 : 0) : 208,
        this.small ? 35 : 22,
        color,
        760,
      );
      if (showCounts) {
        const counts = this.english
          ? b.safeCount + ' safe · ' + b.bombCount + (b.bombCount === 1 ? ' bomb' : ' bombs')
          : b.safeCount + ' selamat · ' + b.bombCount + ' bom';
        g.fillStyle = this.ink;
        g.font = '580 25px "Royale Inter",system-ui,sans-serif';
        g.fillText(counts, cx, 244 + lift * 0.65, lane.width - 22);
      }
      if (!this.small) {
        const caption = this.english
          ? b.safeCount + ' safe   ·   ' + b.bombCount + (b.bombCount === 1 ? ' bomb' : ' bombs')
          : b.safeCount + ' selamat   ·   ' + b.bombCount + ' bom';
        this.text(g, caption, cx, 236, 17, this.ink, 580);
      }
      this.drawBridge(g, lane, engine.worldTime);
    }
  }
  private shine(g: CanvasRenderingContext2D, x: number, y: number, r: number, fill: string) {
    g.save();
    g.translate(x, y);
    g.fillStyle = fill;
    g.beginPath();
    g.moveTo(0, -r);
    g.quadraticCurveTo(r * 0.12, -r * 0.12, r, 0);
    g.quadraticCurveTo(r * 0.12, r * 0.12, 0, r);
    g.quadraticCurveTo(-r * 0.12, r * 0.12, -r, 0);
    g.quadraticCurveTo(-r * 0.12, -r * 0.12, 0, -r);
    g.fill();
    g.restore();
  }

  // A recessed grid seen through the glass. The rails sit below the panes.
  private bridgeBed(g: CanvasRenderingContext2D) {
    g.save();
    const sky = g.createLinearGradient(0, this.trackTop, 0, this.trackEnd);
    sky.addColorStop(0, this.dark ? '#101c36' : '#edf4ff');
    sky.addColorStop(0.56, this.dark ? '#0e1931' : '#dceaff');
    sky.addColorStop(1, this.dark ? '#0c162e' : '#edf5ff');
    this.box(g, 130, this.trackTop + 1, 980, this.trackEnd - this.trackTop + 2, 19, sky);
    g.clip();
    g.lineWidth = 1.2;
    g.strokeStyle = this.dark ? '#a5ceff12' : '#638ac324';
    g.beginPath();
    for (let x = 140; x < 1110; x += 32) {
      g.moveTo(x, this.trackTop);
      g.lineTo(x, this.trackEnd + 10);
    }
    for (let y = this.trackTop + 13; y < this.trackEnd + 10; y += 32) {
      g.moveTo(130, y);
      g.lineTo(1110, y);
    }
    g.stroke();
    for (const x of this.extension > 180 ? [162, 1078] : [180, 473, 767, 1060]) {
      g.strokeStyle = this.dark ? '#abc1fc33' : '#88a7dc55';
      g.setLineDash([6, 9]);
      g.lineWidth = 2;
      g.beginPath();
      g.moveTo(x, this.trackTop + 5);
      g.lineTo(x, this.trackEnd + 7);
      g.stroke();
      g.setLineDash([]);
      for (const y of [325, 449, 573].map((v) => this.boardY(v))) {
        this.box(g, x - 4, y - 4, 8, 8, 4, this.paper, this.dark ? '#6f85af' : '#a5bee3');
      }
    }
    g.restore();
  }

  // Diagonal reflections stay aligned across adjacent panes. The upper rim
  // catches the light while the tinted lower edge shows the thickness.
  private glass(
    g: CanvasRenderingContext2D,
    x: number,
    y: number,
    w: number,
    h: number,
    pigment: string,
    light: number,
    active: boolean,
    large = false,
  ) {
    const r = large ? 22 : 15;
    const edge = g.createLinearGradient(x, y, x + w, y);
    edge.addColorStop(0, pigment + 'cc');
    edge.addColorStop(0.15, pigment + '95');
    edge.addColorStop(0.77, pigment + '70');
    edge.addColorStop(1, pigment + 'c8');
    this.box(g, x + 1, y + 10, w - 2, h, r, '#18367616');
    this.box(g, x, y + 7, w, h, r, edge, pigment + '95');
    const tint = g.createLinearGradient(x, y, x + w * 0.6, y + h);
    if (active) {
      tint.addColorStop(0, pigment + '88');
      tint.addColorStop(1, pigment);
    } else {
      tint.addColorStop(0, this.dark ? '#263f63dd' : '#ffffffee');
      tint.addColorStop(0.55, this.dark ? '#182d50cc' : '#ffffff9a');
      tint.addColorStop(1, this.dark ? '#1a294bcc' : '#ffffff44');
    }
    this.box(g, x, y, w, h, r, tint, pigment + 'b0');
    g.save();
    g.clip();
    const refract = g.createLinearGradient(x, y, x + w, y + h * 0.7);
    refract.addColorStop(0, pigment + '0a');
    refract.addColorStop(0.67, pigment + (large ? '0e' : '40'));
    refract.addColorStop(1, pigment + '20');
    g.fillStyle = refract;
    g.fillRect(x, y, w, h);
    const strip = (from: number, width: number, alpha: number) => {
      g.globalAlpha = alpha;
      g.fillStyle = '#fff';
      g.beginPath();
      g.moveTo(x + from * w, y);
      g.lineTo(x + (from + width) * w, y);
      g.lineTo(x + (from + width) * w - h * 0.78, y + h);
      g.lineTo(x + from * w - h * 0.78, y + h);
      g.closePath();
      g.fill();
    };
    const strength = (this.dark ? 0.16 : 0.58) * (active ? 0.5 : 1);
    strip(0.36, 0.24, strength);
    strip(0.672, 0.055, strength * 0.86);
    strip(1.48, 0.17, strength * 0.54);
    if (!this.reduced && light < 2.2) strip(light - 0.15, 0.12, this.dark ? 0.12 : 0.33);
    g.globalAlpha = 1;
    // Inset specular bevel and the reflected lower edge.
    const rim = g.createLinearGradient(x, y, x, y + h);
    rim.addColorStop(0, '#ffffffed');
    rim.addColorStop(0.58, '#ffffff28');
    rim.addColorStop(1, '#ffffffaf');
    this.roundRect(g, x + 2, y + 2, w - 4, h - 4, r - 2);
    g.strokeStyle = rim;
    g.lineWidth = 3;
    g.stroke();
    g.lineWidth = 2.7;
    g.lineCap = 'round';
    g.strokeStyle = '#ffffffdd';
    g.beginPath();
    g.moveTo(x + 6, y + 22);
    g.quadraticCurveTo(x + 5, y + 5, x + 21, y + 6);
    g.lineTo(x + 28, y + 6);
    g.stroke();
    g.restore();
  }

  private drawBridge(g: CanvasRenderingContext2D, b: BridgeData, time: number) {
    const rowH = (this.trackEnd - this.trackTop) / b.rowsCount,
      colW = b.width / 2;
    const pigment = (this.dark ? ['#5288ff', '#19bd9b', '#976aff'] : ['#558eff', '#18bc9a', '#a276ff'])[b.id];
    for (const tile of b.tiles) {
      const x = b.x + tile.col * colW + 4,
        y = this.trackEnd - (tile.row + 1) * rowH + 4;
      const w = colW - 8,
        h = rowH - 19;
      if (tile.state === 'shattered') continue;
      const hit = tile.state === 'bomb',
        active = tile.state !== 'idle';
      const color = hit ? '#e9415b' : active ? '#009469' : pigment;
      const light = (time * 2.5 + b.id * 3.4 + tile.row * 0.8 - tile.col + 12) % 12;
      const phase = Math.min(1, tile.flashTimer / (hit ? 1.25 : 0.85));
      g.save();
      if (!this.reduced && active) g.translate(0, 6 * Math.sin(Math.PI * phase) * phase);
      this.glass(g, x, y, w, h, color, light, active);
      if (!active && (tile.row + tile.col + b.id) % 3 === 0) {
        const glint = this.reduced ? 6 : 6 + 3 * Math.sin(3 * time + tile.row);
        this.shine(g, x + w - 12, y + 13, glint, '#ffffff');
        this.shine(g, x + w - 18, y + 22, 3, '#ffffffd9');
      }
      g.translate(x + w / 2, y + h / 2);
      const chevron = 1 + (this.scaleUp - 1) * 0.52;
      g.scale(chevron, chevron);
      if (active && !this.reduced) {
        g.beginPath();
        g.arc(0, 0, 14 + 34 * (1 - phase), 0, Math.PI * 2);
        g.lineWidth = 3;
        g.strokeStyle = 'rgba(255,255,255,' + phase + ')';
        g.stroke();
      }
      g.lineCap = 'round';
      g.lineJoin = 'round';
      if (hit) {
        // Short fracture branches radiate from the impact.
        g.strokeStyle = '#ffffff97';
        g.lineWidth = 2;
        for (let i = 0; i < 5; i++) {
          g.rotate((Math.PI * 2) / 5);
          g.beginPath();
          g.moveTo(15, 3);
          g.lineTo(28, -5);
          g.lineTo(32, 0);
          g.lineTo(50, -12);
          g.moveTo(28, -5);
          g.lineTo(29, -16);
          g.stroke();
        }
      }
      g.beginPath();
      if (tile.state === 'safe') {
        g.moveTo(-15, 0);
        g.lineTo(-5, 11);
        g.lineTo(16, -12);
      } else if (hit) {
        g.moveTo(-10, -10);
        g.lineTo(10, 10);
        g.moveTo(10, -10);
        g.lineTo(-10, 10);
      } else {
        for (const dy of [-5, 6]) {
          g.moveTo(-12, dy + 4);
          g.lineTo(0, dy - 5);
          g.lineTo(12, dy + 4);
        }
        g.lineWidth = 8;
        g.strokeStyle = '#ffffff75';
        g.stroke();
      }
      g.strokeStyle = active ? '#ffffff' : this.tracks[b.id] + (this.dark ? 'e5' : 'b0');
      g.lineWidth = 5;
      g.stroke();
      g.restore();
    }
  }

  private drawRound2Arena(g: CanvasRenderingContext2D, engine: ZonPeluangEngine) {
    this.surface(g);
    const colors = this.dark
      ? ['#87baff', '#ff8798', '#ffce62', '#5adebb']
      : ['#2456e6', '#cb334a', '#b56705', '#008566'];
    const charging = engine.subPhase === 'active' && engine.timer <= 3;
    for (const z of engine.zones) {
      const color = colors[z.id],
        cx = z.x + z.width / 2,
        cy = this.boardY(z.y + z.height / 2);
      this.glass(
        g,
        z.x,
        this.boardY(z.y),
        z.width,
        z.height * this.stretch,
        color,
        (engine.worldTime + z.id * 2) % 10,
        z.hitFlash > 0.05,
        true,
      );
      g.save();
      g.translate(cx, cy);
      const sign = Math.min(this.scaleUp, 1.46);
      g.scale(sign, sign);
      g.translate(-cx, -cy);
      this.box(g, cx - 122, cy - 78, 244, 156, 22, this.paper + 'da', color + '58');
      this.text(g, this.tr(z.name), cx, cy - 47, 28, color, 760);
      this.text(g, z.laserNum + '/' + z.laserDen, cx, cy + 4, 50);
      this.text(g, this.english ? 'Laser risk' : 'Peluang laser', cx, cy + 48, 22, this.ink, 580);
      g.restore();
      for (const edge of [0, 1]) {
        const x = z.x + 26 + edge * (z.width - 52);
        this.box(g, x - 9, this.boardY(z.y) + 17, 18, 18, 9, charging ? '#e4445b' : color + '70');
      }
    }
    this.text(
      g,
      this.english ? 'LASER ZONES' : 'ZON LASER',
      620,
      this.boardY(125),
      Math.min(36, 22 * this.scaleUp),
      this.accent,
      750,
    );
    this.text(
      g,
      this.english ? 'Avoid the centre line' : 'Elakkan garisan tengah',
      620,
      this.boardY(763),
      Math.min(30, 20 * this.scaleUp),
    );
  }

  private drawRound2Lasers(ctx: CanvasRenderingContext2D, engine: ZonPeluangEngine): void {
    // Warning dotted targeting beams in last 2.5s of active phase
    if (engine.subPhase === 'active' && engine.timer <= 2.5) {
      ctx.save();
      ctx.setLineDash([10, 10]);
      ctx.strokeStyle = 'rgba(255, 46, 99, 0.35)';
      ctx.lineWidth = 2.5;
      for (const z of engine.zones) {
        const cx = z.x + z.width / 2;
        const cy = z.y + z.height / 2;
        ctx.beginPath();
        ctx.moveTo(cx, R2_ARENA_TOP - 40);
        ctx.lineTo(cx, cy);
        ctx.stroke();
      }
      ctx.restore();
    }

    // Active sweeping & strike beams during resolving
    for (const beam of engine.laserBeams) {
      const ratio = Math.max(0, beam.life / beam.maxLife);
      ctx.save();
      ctx.lineCap = 'round';

      // Outer neon glow
      ctx.strokeStyle = beam.color;
      ctx.globalAlpha = 0.38 * ratio;
      ctx.lineWidth = beam.width * 2.8;
      ctx.beginPath();
      ctx.moveTo(beam.x1, beam.y1);
      ctx.lineTo(beam.x2, beam.y2);
      ctx.stroke();

      // Middle colored beam
      ctx.globalAlpha = 0.9 * ratio;
      ctx.lineWidth = beam.width;
      ctx.stroke();

      // White-hot core
      ctx.strokeStyle = '#ffffff';
      ctx.globalAlpha = ratio;
      ctx.lineWidth = Math.max(2, beam.width * 0.42);
      ctx.stroke();
      ctx.restore();
    }
  }

  // ============================================================
  // ROUND 3: MESIN GACHA ROYALE ARENA
  // ============================================================

  private drawRound3Arena(g: CanvasRenderingContext2D, engine: ZonPeluangEngine) {
    this.surface(g);
    this.box(g, 130, this.boardY(150), 980, 602 * this.stretch, 26, this.dark ? '#203354' : '#eff4ff');
    this.text(
      g,
      this.english ? 'CROWNS PER SPIN' : 'MAHKOTA SETIAP PUTARAN',
      620,
      this.boardY(122),
      Math.min(35, 21 * this.scaleUp),
      this.accent,
    );
    for (const m of engine.machines) {
      const color = this.tracks[m.id],
        s = getMachineExperimentalRate(m);
      const wide = this.scaleUp > 1.17,
        width = wide ? 270 : 252;
      const x = m.x - width / 2,
        y = this.boardY(167),
        height = 88 * this.stretch;
      this.box(g, x, y, width, height, 18, this.paper, this.line);
      this.text(g, this.tr(m.label), m.x, y + height * 0.26, wide ? 29 : 20, color, 740);
      this.text(
        g,
        s.crowns + '/' + s.total + '  ·  ' + Math.round(s.rate * 100) + '%',
        m.x,
        y + height * 0.58,
        wide ? 31 : 22,
      );
      this.box(g, x + 20, y + height * 0.82, width - 40, 6 * this.scaleUp, 6, this.line);
      this.box(g, x + 20, y + height * 0.82, (width - 40) * s.rate, 6 * this.scaleUp, 6, color);
      g.save();
      g.translate(m.x, this.boardY(m.padY));
      g.scale(this.scaleUp, this.scaleUp);
      g.beginPath();
      g.ellipse(0, 0, m.padRadius, m.padRadius * 0.76, 0, 0, Math.PI * 2);
      g.fillStyle = color + '23';
      g.fill();
      g.lineWidth = 3;
      g.strokeStyle = color;
      g.stroke();
      if (m.cooldown <= 0) this.text(g, this.english ? 'SPIN' : 'PUTAR', 0, 0, 20, color);
      else {
        g.beginPath();
        g.arc(0, 0, 24, -Math.PI / 2, Math.PI * (1.5 - (2 * m.cooldown) / m.maxCooldown));
        g.stroke();
      }
      g.restore();
    }
  }
  private drawGachaMachine(ctx: CanvasRenderingContext2D, m: GachaMachineData, t: number): void {
    const bounce = Math.sin(m.bounceAnim * Math.PI) * 0.14;
    const scaleX = 1 + bounce;
    const scaleY = 1 - bounce * 0.7;

    ctx.save();
    ctx.translate(m.x, this.boardY(m.y));
    ctx.scale(scaleX * this.scaleUp, scaleY * this.scaleUp);

    // Ground shadow
    ctx.fillStyle = 'rgba(27, 53, 101, 0.17)';
    ctx.beginPath();
    ctx.ellipse(0, 48, 60, 20, 0, 0, Math.PI * 2);
    ctx.fill();

    // Machine cabinet body (2.5D rounded trapezoid box)
    const bodyGrad = ctx.createLinearGradient(-50, -25, 50, 48);
    bodyGrad.addColorStop(0, this.tracks[m.id]);
    bodyGrad.addColorStop(1, '#173467');
    ctx.fillStyle = bodyGrad;
    this.roundRect(ctx, -48, -14, 96, 62, 16);
    ctx.fill();
    ctx.strokeStyle = m.flashTimer > 0 ? m.flashColor : this.tracks[m.id];
    ctx.lineWidth = m.flashTimer > 0 ? 5 : 3.5;
    ctx.stroke();

    // Dispenser chute slot at front
    ctx.fillStyle = '#09041c';
    this.roundRect(ctx, -24, 16, 48, 22, 8);
    ctx.fill();
    ctx.strokeStyle = '#94a3b8';
    ctx.lineWidth = 2;
    ctx.stroke();

    // Giant Transparent Glass Capsule Dome on Top!
    ctx.fillStyle = this.paper;
    ctx.beginPath();
    ctx.arc(0, -40, 44, 0, Math.PI * 2);
    ctx.fill();

    // Colorful bouncing capsules inside the dome!
    const capColors = ['#facc15', '#38bdf8', '#f472b6', '#a855f7', '#34d399', '#fb923c'];
    for (let i = 0; i < 9; i++) {
      const ang = (i / 9) * Math.PI * 2 + t * 0.9;
      const rad = 12 + (i % 3) * 8;
      const cx = Math.cos(ang) * rad;
      const cy =
        -38 + Math.sin(ang) * rad * 0.8 + (m.bounceAnim > 0 ? -Math.sin(m.bounceAnim * Math.PI) * 10 : 0);
      ctx.fillStyle = capColors[i % capColors.length];
      ctx.beginPath();
      ctx.arc(cx, cy, 8, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = 'rgba(255,255,255,0.65)';
      ctx.beginPath();
      ctx.arc(cx - 2.5, cy - 2.5, 2.5, 0, Math.PI * 2);
      ctx.fill();
    }

    // Dome specular shine & glowing neon ring
    ctx.strokeStyle = this.tracks[m.id];
    ctx.lineWidth = 3.5;
    ctx.beginPath();
    ctx.arc(0, -40, 44, 0, Math.PI * 2);
    ctx.stroke();

    ctx.strokeStyle = 'rgba(255, 255, 255, 0.5)';
    ctx.lineWidth = 4;
    ctx.lineCap = 'round';
    ctx.beginPath();
    ctx.arc(0, -40, 34, -Math.PI * 0.82, -Math.PI * 0.45);
    ctx.stroke();

    // Top crown knob
    ctx.fillStyle = this.tracks[m.id];
    this.roundRect(ctx, -18, -90, 36, 12, 6);
    ctx.fill();

    ctx.restore();
  }

  private drawGachaDrop(ctx: CanvasRenderingContext2D, d: GachaDrop, t: number): void {
    ctx.save();

    ctx.translate(0, this.boardY(d.y) - d.y);
    if (d.type === 'bomb') {
      // Expanding red-purple warning blast radius on floor!
      const blastR = 78;
      const progress = Math.max(0, 1 - d.fuseTimer / d.maxFuse);
      ctx.fillStyle = `rgba(192, 132, 252, ${0.14 + progress * 0.22})`;
      ctx.beginPath();
      ctx.arc(d.x, d.y, blastR, 0, Math.PI * 2);
      ctx.fill();

      ctx.strokeStyle = progress > 0.7 ? '#f43f5e' : '#c084fc';
      ctx.lineWidth = 2.5;
      ctx.beginPath();
      ctx.arc(d.x, d.y, blastR, 0, Math.PI * 2);
      ctx.stroke();

      // Inner filling fuse ring
      ctx.fillStyle = `rgba(244, 63, 94, ${0.25 + progress * 0.25})`;
      ctx.beginPath();
      ctx.arc(d.x, d.y, blastR * progress, 0, Math.PI * 2);
      ctx.fill();

      // Bomb shadow
      ctx.fillStyle = 'rgba(0, 0, 0, 0.45)';
      ctx.beginPath();
      ctx.ellipse(d.x, d.y + 4, 14, 7, 0, 0, Math.PI * 2);
      ctx.fill();

      // Cartoon smoke bomb body
      const by = d.y - d.z;
      const pulse = 1 + Math.sin(t * 28) * 0.1;
      ctx.translate(d.x, by);
      ctx.scale(pulse, pulse);

      ctx.fillStyle = '#1e293b';
      ctx.strokeStyle = progress > 0.65 ? '#fb7185' : '#c084fc';
      ctx.lineWidth = 2.5;
      ctx.beginPath();
      ctx.arc(0, 0, 13, 0, Math.PI * 2);
      ctx.fill();
      ctx.stroke();

      // Specular dot
      ctx.fillStyle = 'rgba(255,255,255,0.45)';
      ctx.beginPath();
      ctx.arc(-4, -4, 3.5, 0, Math.PI * 2);
      ctx.fill();

      // Sparkling fuse
      ctx.strokeStyle = '#fdba74';
      ctx.lineWidth = 2.5;
      ctx.beginPath();
      ctx.moveTo(4, -11);
      ctx.quadraticCurveTo(10, -18, 14, -15);
      ctx.stroke();

      ctx.fillStyle = '#fef08a';
      ctx.beginPath();
      ctx.arc(14, -15, 4 + Math.sin(t * 40) * 1.5, 0, Math.PI * 2);
      ctx.fill();
    } else {
      // Gold Crown collectible!
      const hover = Math.sin(t * 7 + d.id) * 4;
      const cy = d.y - d.z - 10 + hover;

      // Glowing golden floor ring
      ctx.fillStyle = 'rgba(250, 204, 21, 0.24)';
      ctx.beginPath();
      ctx.ellipse(d.x, d.y + 2, 20, 10, 0, 0, Math.PI * 2);
      ctx.fill();

      this.drawCrownIcon(ctx, d.x, cy, 17);
    }

    ctx.restore();
  }

  // ============================================================
  // DEPTH-SORTED ENTITIES & CHIBI AVATARS
  // ============================================================

  private drawEntitiesDepthSorted(ctx: CanvasRenderingContext2D, engine: ZonPeluangEngine): void {
    type Drawable = { y: number; draw: () => void };
    const list: Drawable[] = [];

    // Round 3 Gacha Machines
    if (engine.round === 3) {
      for (const m of engine.machines) {
        list.push({
          y: m.y + 34,
          draw: () => this.drawGachaMachine(ctx, m, engine.worldTime),
        });
      }
      for (const d of engine.drops) {
        if (!d.done) {
          list.push({
            y: d.y,
            draw: () => this.drawGachaDrop(ctx, d, engine.worldTime),
          });
        }
      }
    }

    // Round 3 leader ID for floating royal crown
    let leaderId = '';
    if (engine.round === 3) {
      const ranked = engine.getRound3Ranking();
      if (ranked.length > 0 && ranked[0].crowns > 0) {
        leaderId = ranked[0].id;
      }
    }

    for (const p of engine.players) {
      if (!p.alive && p.knockoutAnim <= 0) continue;
      list.push({
        y: p.id === this.localId ? 9999 : p.y,
        draw: () => {
          ctx.save();
          ctx.translate(0, this.boardY(p.y) - p.y);
          this.drawChibiPlayer(ctx, p, engine.worldTime);
          ctx.restore();
        },
      });
    }

    list.sort((a, b) => a.y - b.y);
    for (const item of list) {
      item.draw();
    }
    this.drawNames(ctx, engine.players, leaderId);
  }

  private drawChibiPlayer(ctx: CanvasRenderingContext2D, p: PlayerEntity, t: number = 0): void {
    ctx.save();

    if (this.small) {
      ctx.translate(p.x, p.y);
      const factor = this.runnerScale(p);
      ctx.scale(factor, factor);
      ctx.translate(-p.x, -p.y);
    }
    const speed = Math.hypot(p.vx, p.vy);
    const moving = speed > 22 && p.alive;
    const bounceY = moving && p.z === 0 ? Math.abs(Math.sin(p.stridePhase)) * 5 : 0;

    // 1. Ground Shadow
    const shadowScale = Math.max(0.35, 1 - p.z / 220);
    ctx.fillStyle = 'rgba(6, 24, 72, 0.17)';
    ctx.beginPath();
    ctx.ellipse(p.x, p.y + 11, 16 * shadowScale, 8 * shadowScale, 0, 0, Math.PI * 2);
    ctx.fill();

    // Human player highlight ring on ground so you NEVER lose track of yourself!
    if (p.id === this.localId && p.alive) {
      const ringPulse = 1 + Math.sin(t * 7) * 0.08;
      ctx.strokeStyle = p.shieldActive ? '#07accd' : this.accent;
      ctx.lineWidth = 3;
      ctx.beginPath();
      ctx.ellipse(p.x, p.y + 10, 22 * ringPulse, 11 * ringPulse, 0, 0, Math.PI * 2);
      ctx.stroke();
    }

    // Translate to elevated character position
    ctx.translate(p.x, p.y - p.z - bounceY);

    if (!p.alive && p.knockoutAnim > 0) {
      ctx.rotate(p.spinAngle);
    }

    // Playful Fall Guys squash & stretch
    const sx = p.squish < 1 ? 1 + (1 - p.squish) * 0.8 : 1 - (p.squish - 1) * 0.4;
    const sy = p.squish;
    ctx.scale(sx, sy);

    // 2. Cute tiny backpack behind hoodie (when facing away/side)
    if (p.facingY <= 0.35) {
      ctx.fillStyle = p.palette.backpack;
      ctx.strokeStyle = '#140836';
      ctx.lineWidth = 2;
      this.roundRect(ctx, -10, -14, 20, 16, 6);
      ctx.fill();
      ctx.stroke();
    }

    // 3. Running stubby legs & shoes
    const legSwing = moving ? Math.sin(p.stridePhase) * 5.5 : 0;
    ctx.fillStyle = '#1e293b';
    ctx.beginPath();
    ctx.ellipse(-6, 8 + legSwing * 0.5, 5.5, 4.5, 0, 0, Math.PI * 2);
    ctx.ellipse(6, 8 - legSwing * 0.5, 5.5, 4.5, 0, 0, Math.PI * 2);
    ctx.fill();

    // 4. Rounded Hoodie Body
    const bodyGrad = ctx.createLinearGradient(-13, -15, 13, 10);
    bodyGrad.addColorStop(0, p.palette.hoodie);
    bodyGrad.addColorStop(1, p.palette.hoodieDark);
    ctx.fillStyle = bodyGrad;
    ctx.strokeStyle = '#140836';
    ctx.lineWidth = 2.4;
    this.roundRect(ctx, -13, -15, 26, 22, 10);
    ctx.fill();
    ctx.stroke();

    // Little swinging arms
    const armSwing = moving ? Math.cos(p.stridePhase) * 4 : 0;
    ctx.fillStyle = p.palette.hoodie;
    ctx.beginPath();
    ctx.ellipse(-14, -4 + armSwing, 4.5, 6.5, 0.25, 0, Math.PI * 2);
    ctx.ellipse(14, -4 - armSwing, 4.5, 6.5, -0.25, 0, Math.PI * 2);
    ctx.fill();
    ctx.stroke();

    // Hoodie stripe accent
    ctx.fillStyle = p.palette.accent;
    ctx.fillRect(-7, -7, 14, 4);

    // 5. Oversized Cute Chibi Head
    ctx.fillStyle = p.palette.skin;
    ctx.strokeStyle = '#140836';
    ctx.lineWidth = 2.4;
    ctx.beginPath();
    ctx.arc(0, -24, 14.5, 0, Math.PI * 2);
    ctx.fill();
    ctx.stroke();

    // Face features (eyes + cute blush, slight directional shift)
    const lookX = p.facingX * 3.5;
    const lookY = Math.max(-2, p.facingY * 2.5);
    if (p.facingY > -0.82 || !p.alive || p.stunTimer > 0) {
      if (p.stunTimer > 0 || !p.alive) {
        // Dizzy X-eyes!
        ctx.strokeStyle = '#1e1b4b';
        ctx.lineWidth = 2.2;
        [-4.5, 4.5].forEach((ex) => {
          ctx.beginPath();
          ctx.moveTo(ex + lookX - 2.5, -24 + lookY - 2.5);
          ctx.lineTo(ex + lookX + 2.5, -24 + lookY + 2.5);
          ctx.moveTo(ex + lookX + 2.5, -24 + lookY - 2.5);
          ctx.lineTo(ex + lookX - 2.5, -24 + lookY + 2.5);
          ctx.stroke();
        });
      } else {
        // Bright chibi eyes with shine
        ctx.fillStyle = '#0f172a';
        ctx.beginPath();
        ctx.ellipse(-4.5 + lookX, -23.5 + lookY, 2.5, 3.2, 0, 0, Math.PI * 2);
        ctx.ellipse(4.5 + lookX, -23.5 + lookY, 2.5, 3.2, 0, 0, Math.PI * 2);
        ctx.fill();

        ctx.fillStyle = '#ffffff';
        ctx.beginPath();
        ctx.arc(-5.2 + lookX, -24.7 + lookY, 1.1, 0, Math.PI * 2);
        ctx.arc(3.8 + lookX, -24.7 + lookY, 1.1, 0, Math.PI * 2);
        ctx.fill();

        // Rosy cheeks
        ctx.fillStyle = 'rgba(244, 114, 182, 0.45)';
        ctx.beginPath();
        ctx.ellipse(-8.5 + lookX, -20.5 + lookY, 2.4, 1.4, 0, 0, Math.PI * 2);
        ctx.ellipse(8.5 + lookX, -20.5 + lookY, 2.4, 1.4, 0, 0, Math.PI * 2);
        ctx.fill();
      }
    }

    // 6. Stylized Headwear
    this.drawHeadwear(ctx, p);

    // 7. Dizzy orbiting stars when stunned in Round 3
    if (p.stunTimer > 0) {
      for (let i = 0; i < 3; i++) {
        const ang = t * 8 + (i * Math.PI * 2) / 3;
        this.drawStar(ctx, Math.cos(ang) * 16, -42 + Math.sin(ang) * 5, 5, '#facc15');
      }
    }

    // 8. Active PERISAI (Glowing Hex Energy Shield Dome!)
    if (p.shieldActive && p.alive) {
      const sp = 1 + Math.sin(t * 10) * 0.05;
      ctx.save();
      ctx.scale(sp, sp);
      const shieldGrad = ctx.createRadialGradient(0, -14, 6, 0, -14, 30);
      shieldGrad.addColorStop(0, 'rgba(56, 189, 248, 0.08)');
      shieldGrad.addColorStop(0.7, 'rgba(56, 189, 248, 0.34)');
      shieldGrad.addColorStop(1, 'rgba(103, 232, 249, 0.78)');
      ctx.fillStyle = shieldGrad;
      ctx.beginPath();
      ctx.arc(0, -14, 30, 0, Math.PI * 2);
      ctx.fill();

      ctx.strokeStyle = '#67e8f9';
      ctx.lineWidth = 2.6;
      ctx.stroke();

      // Orbiting shield shimmer arc
      ctx.strokeStyle = '#fef08a';
      ctx.lineWidth = 3;
      ctx.beginPath();
      ctx.arc(0, -14, 32, t * 4, t * 4 + 1.2);
      ctx.stroke();
      ctx.restore();
    }

    ctx.restore();
  }

  // Lay out name tags after the runners so a runner in front never paints
  // over another player's name. Local and room players have priority.
  private runnerScale(p: PlayerEntity) {
    return this.small ? (p.isHuman ? 1.14 : 1) + Math.min(0.49, this.extension * 0.0008) : 1;
  }
  private drawNames(ctx: CanvasRenderingContext2D, players: PlayerEntity[], leaderId: string) {
    const live = players.filter((p) => p.alive && p.name);
    const crowded = live.filter((p) => p.isHuman).length > 4;
    const priority = (p: PlayerEntity) => (p.id === this.localId ? 2 : Number(p.isHuman));
    live.sort((a, b) => priority(b) - priority(a));
    const labels: { cx: number; cy: number; w: number; h: number }[] = [];
    const heads = live.map((p) => ({
      cx: p.x,
      cy: this.boardY(p.y) - (p.z + 22) * this.runnerScale(p),
      w: 36 * this.runnerScale(p),
      h: 42 * this.runnerScale(p),
    }));
    const overlaps = (
      a: { cx: number; cy: number; w: number; h: number },
      x: number,
      y: number,
      w: number,
      h: number,
    ) => Math.abs(a.cx - x) * 2 < a.w + w + 3 && Math.abs(a.cy - y) * 2 < a.h + h + 2;
    ctx.save();
    for (const p of live) {
      const own = p.id === this.localId;
      const height = this.small ? 30 : p.isHuman ? 24 : 21;
      const size = this.small ? 23 : p.isHuman ? 16 : 15;
      const weight = p.isHuman ? 750 : 630;
      ctx.font = weight + ' ' + size + 'px "Royale Inter",system-ui,sans-serif';
      const width = Math.min(p.isHuman ? 105 : 86, Math.max(44, ctx.measureText(p.name).width + 14));
      const x = Math.min(1135 - width / 2, Math.max(105 + width / 2, p.x));
      const y0 = this.boardY(p.y) - (p.z + 46) * this.runnerScale(p) - height / 2 - 3;
      // In a full room, players often gather at the same machine. Keep
      // your own label visible and restore nearby names as space opens up.
      let y = crowded && !own ? null : Math.max(85, y0);
      for (let row = 0; row < (crowded ? 3 : 7); row++) {
        const ty = Math.max(83, y0 - row * (height + 3));
        if (
          !labels.some((a) => overlaps(a, x, ty, width, height)) &&
          (own || !heads.some((a) => overlaps(a, x, ty, width, height)))
        ) {
          y = ty;
          break;
        }
      }
      if (y === null) continue;
      labels.push({ cx: x, cy: y, w: width, h: height });
      if (y0 - y > 10) {
        ctx.strokeStyle = p.isHuman ? this.accent : this.ink + '7a';
        ctx.lineWidth = 1.6;
        ctx.beginPath();
        ctx.moveTo(x, y + height / 2);
        ctx.lineTo(p.x, y0 + 10);
        ctx.stroke();
      }
      const bg = own ? (this.dark ? '#2855bd' : this.accent) : p.isHuman ? '#284774' : this.paper;
      this.box(
        ctx,
        x - width / 2,
        y - height / 2,
        width,
        height,
        height / 2,
        bg,
        p.isHuman ? '#ffffff' : this.dark ? '#6882ad' : '#bbcae0',
      );
      if (p.isHuman) {
        ctx.fillStyle = bg;
        ctx.beginPath();
        ctx.moveTo(x - 6, y + height / 2 - 2);
        ctx.lineTo(x, y + height / 2 + 4);
        ctx.lineTo(x + 6, y + height / 2 - 2);
        ctx.fill();
      }
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillStyle = p.isHuman ? '#ffffff' : this.ink;
      ctx.fillText(p.name, x, y + 0.5, width - 10);
      if (p.id === leaderId) this.drawCrownIcon(ctx, x, y - height / 2 - 12, 12);
    }
    ctx.restore();
  }

  private drawHeadwear(ctx: CanvasRenderingContext2D, p: PlayerEntity): void {
    const hw = p.palette.headwear;
    const col = p.palette.headwearColor;

    ctx.save();
    ctx.strokeStyle = '#140836';
    ctx.lineWidth = 2;

    if (hw === 'cap') {
      ctx.fillStyle = col;
      ctx.beginPath();
      ctx.arc(0, -27, 14.5, Math.PI, Math.PI * 2);
      ctx.closePath();
      ctx.fill();
      ctx.stroke();
      // Cap bill
      ctx.fillStyle = p.palette.accent;
      ctx.beginPath();
      ctx.ellipse(p.facingX * 5, -27, 11, 3.8, 0, 0, Math.PI * 2);
      ctx.fill();
      ctx.stroke();
    } else if (hw === 'beanie') {
      ctx.fillStyle = col;
      ctx.beginPath();
      ctx.arc(0, -28, 14.5, Math.PI * 0.95, Math.PI * 2.05);
      ctx.closePath();
      ctx.fill();
      ctx.stroke();
      // Pom-pom
      ctx.fillStyle = p.palette.accent;
      ctx.beginPath();
      ctx.arc(0, -43, 5, 0, Math.PI * 2);
      ctx.fill();
      ctx.stroke();
    } else if (hw === 'headphones') {
      // Hair cap
      ctx.fillStyle = '#312e81';
      ctx.beginPath();
      ctx.arc(0, -27, 14.5, Math.PI, Math.PI * 2);
      ctx.fill();
      // Headphone band + earcups
      ctx.strokeStyle = col;
      ctx.lineWidth = 4;
      ctx.beginPath();
      ctx.arc(0, -25, 16, Math.PI * 1.05, Math.PI * 1.95);
      ctx.stroke();

      ctx.fillStyle = col;
      ctx.strokeStyle = '#140836';
      ctx.lineWidth = 1.8;
      this.roundRect(ctx, -18, -29, 6, 11, 3);
      ctx.fill();
      ctx.stroke();
      this.roundRect(ctx, 12, -29, 6, 11, 3);
      ctx.fill();
      ctx.stroke();
    } else if (hw === 'visor') {
      // Cyber visor
      ctx.fillStyle = '#1e1b4b';
      ctx.beginPath();
      ctx.arc(0, -27, 14.5, Math.PI, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = p.palette.accent;
      this.roundRect(ctx, -11, -28, 22, 6.5, 3);
      ctx.fill();
      ctx.stroke();
    } else {
      this.drawAnimalHood(ctx, p);
    }

    ctx.restore();
  }

  private drawAnimalHood(ctx: CanvasRenderingContext2D, p: PlayerEntity): void {
    const { headwear: animal, headwearColor: fur, accent } = p.palette;
    const ink = '#140836';
    ctx.lineJoin = 'round';
    const oval = (x: number, y: number, rx: number, ry: number, color: string, outline = false) => {
      ctx.fillStyle = color;
      ctx.beginPath();
      ctx.ellipse(x, y, rx, ry, 0, 0, Math.PI * 2);
      ctx.fill();
      if (outline) ctx.stroke();
    };

    // Keep the silhouette below the player label, even at the top of a jump.
    for (const side of [-1, 1]) {
      ctx.save();
      ctx.scale(side, 1);
      if (animal === 'cat') {
        ctx.fillStyle = fur;
        ctx.beginPath();
        ctx.moveTo(4, -39);
        ctx.quadraticCurveTo(10, -46, 14, -46);
        ctx.quadraticCurveTo(16, -44, 14, -31);
        ctx.closePath();
        ctx.fill();
        ctx.stroke();
        ctx.fillStyle = '#fc96c8';
        ctx.beginPath();
        ctx.moveTo(8, -39);
        ctx.lineTo(12.5, -42.5);
        ctx.lineTo(12.5, -34);
        ctx.fill();
      } else if (animal === 'bunny') {
        ctx.translate(7, -40.5);
        ctx.rotate(side * .15 + .32);
        oval(0, 0, 4.2, 8, fur, true);
        oval(0, 0, 1.85, 5.5, accent);
      } else if (animal === 'bear') {
        oval(11.5, -38, 5.6, 5.6, fur, true);
        oval(11.5, -38, 3, 3, '#6f3826');
      }
      ctx.restore();
    }
    if (animal === 'dino') {
      ctx.fillStyle = accent;
      ctx.beginPath();
      ctx.moveTo(-13, -32);
      ctx.lineTo(-14, -43);
      ctx.lineTo(-6, -39.5);
      ctx.quadraticCurveTo(0, -55, 6, -39.5);
      ctx.lineTo(14, -43);
      ctx.lineTo(13, -32);
      ctx.fill();
      ctx.stroke();
    }

    // Curve the opening up at the forehead to leave the moving eyes clear.
    ctx.fillStyle = fur;
    ctx.beginPath();
    ctx.arc(0, -26.5, 15, Math.PI, Math.PI * 2);
    ctx.quadraticCurveTo(15, -21, 11, -25);
    ctx.bezierCurveTo(8, -29, -8, -29, -11, -25);
    ctx.quadraticCurveTo(-15, -21, -15, -26.5);
    ctx.fill();
    ctx.stroke();
    ctx.translate(p.facingX * 2, 0);
    for (const side of [-1, 1]) {
      oval(side * 6.3, -34.3, 1.45, 1.95, animal === 'cat' ? accent : ink);
      if (animal === 'cat') {
        oval(side * 9.6, -31, 2, .75, '#fc96c8');
      } else if (animal === 'dino') {
        oval(side * 2.1, -31.2, .95, 1.15, '#285322');
      }
    }
    if (animal === 'dino') {
      ctx.lineWidth = 1.4;
      ctx.fillStyle = '#fff';
      for (const x of [-10.2, 10.2]) {
        ctx.beginPath();
        ctx.moveTo(x - 2.6, -27);
        ctx.lineTo(x + 2.6, -27);
        ctx.lineTo(x, -21.6);
        ctx.closePath();
        ctx.fill();
        ctx.stroke();
      }
    } else {
      if (animal === 'bear') oval(0, -32, 4.3, 3.1, '#ffe4ae');
      oval(0, -32.4, 1.85, 1.35, animal === 'bear' ? ink : '#ff7d9b');
    }
  }

  // ============================================================
  // PARTICLES, FLOATING TEXT & PRIMITIVES
  // ============================================================

  private drawParticles(ctx: CanvasRenderingContext2D, engine: ZonPeluangEngine): void {
    for (const pt of engine.particles) {
      const ratio = Math.max(0, pt.life / pt.maxLife);
      const py = this.boardY(pt.y) - pt.z;

      ctx.save();
      ctx.globalAlpha = pt.alpha * ratio;

      if (pt.kind === 'smoke') {
        ctx.fillStyle = pt.color;
        ctx.beginPath();
        ctx.arc(pt.x, py, pt.size, 0, Math.PI * 2);
        ctx.fill();
      } else if (pt.kind === 'star') {
        ctx.translate(pt.x, py);
        ctx.rotate(pt.rotation);
        this.drawStar(ctx, 0, 0, pt.size, pt.color);
      } else if (pt.kind === 'spark') {
        ctx.fillStyle = pt.color;
        ctx.beginPath();
        ctx.arc(pt.x, py, pt.size * ratio, 0, Math.PI * 2);
        ctx.fill();
      } else if (pt.kind === 'ring') {
        const rad = pt.size * (1 - ratio * 0.75);
        ctx.strokeStyle = pt.color;
        ctx.lineWidth = 6 * ratio;
        ctx.beginPath();
        ctx.ellipse(pt.x, pt.y, rad, rad * 0.65, 0, 0, Math.PI * 2);
        ctx.stroke();
      } else if (pt.kind === 'confetti') {
        ctx.translate(pt.x, py);
        ctx.rotate(pt.rotation);
        ctx.fillStyle = pt.color;
        ctx.fillRect(-pt.size * 0.5, -pt.size * 0.28, pt.size, pt.size * 0.56);
      } else if (pt.kind === 'trail') {
        ctx.fillStyle = pt.color;
        ctx.beginPath();
        ctx.arc(pt.x, py, pt.size * ratio, 0, Math.PI * 2);
        ctx.fill();
      }

      ctx.restore();
    }
  }

  private drawFloatingTexts(ctx: CanvasRenderingContext2D, engine: ZonPeluangEngine): void {
    for (const ft of engine.floatingTexts) {
      const ratio = Math.max(0, ft.life / ft.maxLife);
      const pop = ratio > 0.82 ? 1 + (1 - ratio) * 1.4 : 1;
      ctx.save();
      ctx.globalAlpha = Math.min(1, ratio * 1.6);
      ctx.translate(ft.x, this.boardY(ft.y) - ft.z);
      ctx.scale(ft.scale * pop, ft.scale * pop);
      ctx.font = '900 20px "Royale Inter", system-ui, sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.lineWidth = 5;
      ctx.strokeStyle = ft.strokeColor;
      ctx.strokeText(this.tr(ft.text), 0, 0);
      ctx.fillStyle = ft.color;
      ctx.fillText(this.tr(ft.text), 0, 0);
      ctx.restore();
    }
  }

  private drawCrownIcon(ctx: CanvasRenderingContext2D, x: number, y: number, r: number): void {
    ctx.save();
    ctx.translate(x, y);

    // Warm golden aura
    ctx.fillStyle = 'rgba(250, 204, 21, 0.3)';
    ctx.beginPath();
    ctx.arc(0, 0, r * 1.25, 0, Math.PI * 2);
    ctx.fill();

    // Crown silhouette
    const grad = ctx.createLinearGradient(0, -r, 0, r);
    grad.addColorStop(0, '#fef08a');
    grad.addColorStop(0.5, '#facc15');
    grad.addColorStop(1, '#d97706');
    ctx.fillStyle = grad;
    ctx.strokeStyle = '#cc7312';
    ctx.lineWidth = 1.6;

    ctx.beginPath();
    ctx.moveTo(-r * 0.85, r * 0.55);
    ctx.lineTo(-r * 0.95, -r * 0.4);
    ctx.lineTo(-r * 0.35, r * 0.05);
    ctx.lineTo(0, -r * 0.72);
    ctx.lineTo(r * 0.35, r * 0.05);
    ctx.lineTo(r * 0.95, -r * 0.4);
    ctx.lineTo(r * 0.85, r * 0.55);
    ctx.closePath();
    ctx.fill();
    ctx.stroke();

    this.box(ctx, -0.89 * r, 0.44 * r, 1.78 * r, 0.23 * r, r * 0.1, '#ffdf65', '#d9891b');
    for (const dx of [-1, 0, 1]) {
      ctx.fillStyle = '#ffd356';
      ctx.beginPath();
      ctx.arc(dx * r * 0.95, (dx ? -0.43 : -0.77) * r, r * 0.115, 0, Math.PI * 2);
      ctx.fill();
    }
    // Crown gems
    ctx.fillStyle = '#38bdf8';
    ctx.beginPath();
    ctx.arc(0, r * 0.22, r * 0.16, 0, Math.PI * 2);
    ctx.fill();

    ctx.restore();
  }

  private drawStar(
    ctx: CanvasRenderingContext2D,
    cx: number,
    cy: number,
    outerR: number,
    color: string,
  ): void {
    const innerR = outerR * 0.46;
    ctx.fillStyle = color;
    ctx.strokeStyle = '#78350f';
    ctx.lineWidth = 1.5;
    ctx.beginPath();
    for (let i = 0; i < 10; i++) {
      const r = i % 2 === 0 ? outerR : innerR;
      const ang = (i * Math.PI) / 5 - Math.PI / 2;
      const px = cx + Math.cos(ang) * r;
      const py = cy + Math.sin(ang) * r;
      if (i === 0) ctx.moveTo(px, py);
      else ctx.lineTo(px, py);
    }
    ctx.closePath();
    ctx.fill();
    ctx.stroke();
  }

  private roundRect(
    ctx: CanvasRenderingContext2D,
    x: number,
    y: number,
    w: number,
    h: number,
    r: number,
  ): void {
    const rad = Math.min(r, w / 2, h / 2);
    ctx.beginPath();
    ctx.moveTo(x + rad, y);
    ctx.arcTo(x + w, y, x + w, y + h, rad);
    ctx.arcTo(x + w, y + h, x, y + h, rad);
    ctx.arcTo(x, y + h, x, y, rad);
    ctx.arcTo(x, y, x + w, y, rad);
    ctx.closePath();
  }
}
