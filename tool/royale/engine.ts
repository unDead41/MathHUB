import { arcadeAudio } from './audio';
import { playerName } from './constants';
import {
  ANALISIS_DURATION,
  ARENA_HEIGHT,
  ARENA_WIDTH,
  AVATAR_PALETTES,
  BOT_NAMES,
  GRAVITY,
  PLAYER_BASE_SPEED,
  PLAYER_DASH_COOLDOWN,
  PLAYER_DASH_DURATION,
  PLAYER_DASH_SPEED,
  PLAYER_JUMP_VELOCITY,
  R1_BRIDGE_BOTTOM_Y,
  R1_BRIDGE_TOP_Y,
  R1_FINISH_Y,
  R1_ROWS_COUNT,
  R1_START_Y,
  R2_ARENA_BOTTOM,
  R2_ARENA_LEFT,
  R2_ARENA_RIGHT,
  R2_ARENA_TOP,
  R3_ARENA_BOTTOM,
  R3_ARENA_LEFT,
  R3_ARENA_RIGHT,
  R3_ARENA_TOP,
  ROUND_TITLES,
  SHIELD_DURATION,
  TOTAL_PLAYERS,
} from './constants';
import {
  buildRound1Analisis,
  buildRound2Analisis,
  buildRound3Analisis,
  generateRound1Bridges,
  generateRound2Zones,
  generateRound3Machines,
  getBestBridgeIndex,
  getMachineExperimentalRate,
  getSafestZoneIndex,
  getTrapBridgeIndex,
} from './mathGenerators';
import {
  AIPersonality,
  AnalisisData,
  AvatarPalette,
  BridgeData,
  FloatingText,
  GachaDrop,
  GachaMachineData,
  GameScreen,
  HudSnapshot,
  InputState,
  LaserBeam,
  LaserZoneData,
  LeaderboardEntry,
  MatchStats,
  Particle,
  PlayerEntity,
  RoundNumber,
  RoundSubPhase,
} from './types';

export class ZonPeluangEngine {
  public screen: GameScreen = 'menu';
  public round: RoundNumber = 1;
  public subPhase: RoundSubPhase = 'intro';

  public players: PlayerEntity[] = [];
  public bridges: BridgeData[] = [];
  public zones: LaserZoneData[] = [];
  public laserBeams: LaserBeam[] = [];
  public machines: GachaMachineData[] = [];
  public drops: GachaDrop[] = [];
  public particles: Particle[] = [];
  public floatingTexts: FloatingText[] = [];

  public timer = 0;
  public subPhaseTimer = 0;
  public lastBeepSec = -1;
  public introBanner = '';
  public worldTime = 0;

  // Camera & Juice
  public camX = ARENA_WIDTH / 2;
  public camY = ARENA_HEIGHT / 2;
  public shakeTime = 0;
  public shakeIntensity = 0;
  public flashAlpha = 0;
  public flashColor = '#ffffff';

  // Analisis & Match stats
  public currentAnalisis: AnalisisData | null = null;
  public analisisTimer = 0;
  public finalStats: MatchStats | null = null;
  private pendingGameOverAfterAnalisis = false;
  private nextDropId = 1;

  // Player match tracking
  private playerPalette: AvatarPalette = AVATAR_PALETTES[0];
  private playerName = 'ANDA';
  private roundsCleared = 0;
  private optimalDecisions = 0;
  private totalDecisions = 0;
  private probabilitiesBeaten = 0;
  private shieldSaved = false;
  private playerMachineTriggers: number[] = [0, 0, 0];
  private eliminatedOrderCount = 0;
  private humanEliminationDelay = -1;

  // Input buffer
  private input: InputState = {
    moveX: 0,
    moveY: 0,
    dashPressed: false,
    jumpPressed: false,
    shieldPressed: false,
  };

  private hudCallback: (snap: HudSnapshot) => void;
  private hudEmitAccum = 0;

  constructor(onHudUpdate: (snap: HudSnapshot) => void) {
    this.hudCallback = onHudUpdate;
    this.setupMenuDemo();
  }

  public setInput(partial: Partial<InputState>): void {
    if (partial.moveX !== undefined) this.input.moveX = partial.moveX;
    if (partial.moveY !== undefined) this.input.moveY = partial.moveY;
    if (partial.dashPressed) this.input.dashPressed = true;
    if (partial.jumpPressed) this.input.jumpPressed = true;
    if (partial.shieldPressed) this.input.shieldPressed = true;
  }

  public triggerDash(): void {
    this.input.dashPressed = true;
  }

  public triggerJump(): void {
    this.input.jumpPressed = true;
  }

  public triggerShield(): void {
    this.input.shieldPressed = true;
  }

  public setPlayerCustomization(palette: AvatarPalette, name: string): void {
    this.playerPalette = palette;
    this.playerName = playerName(name) || 'ANDA';
  }

  public setupMenuDemo(): void {
    this.screen = 'menu';
    this.round = 1;
    this.subPhase = 'active';
    this.bridges = generateRound1Bridges();
    this.zones = [];
    this.machines = [];
    this.drops = [];
    this.laserBeams = [];
    this.particles = [];
    this.floatingTexts = [];
    this.currentAnalisis = null;
    this.finalStats = null;
    this.camX = ARENA_WIDTH / 2;
    this.camY = ARENA_HEIGHT / 2 + 20;

    // Demo bots running around playfully on menu background
    this.players = [];
    for (let i = 0; i < 14; i++) {
      const pal = AVATAR_PALETTES[i % AVATAR_PALETTES.length];
      const bIdx = i % 3;
      const b = this.bridges[bIdx];
      this.players.push(
        this.createPlayer({
          id: `demo-${i}`,
          name: BOT_NAMES[i],
          isHuman: false,
          palette: pal,
          x: b.x + 35 + Math.random() * (b.width - 70),
          y: R1_BRIDGE_TOP_Y + 40 + Math.random() * (R1_BRIDGE_BOTTOM_Y - R1_BRIDGE_TOP_Y + 60),
          aiType: 'random',
        })
      );
    }
    this.emitHud();
  }

  // Only the host advances physics and samples probabilities. Each friend
  // occupies one of the original twenty slots, with independent controls.
  private remotes = new Map<string, InputState>();

  public control(index: number, input: InputState): void {
    const target = this.remotes.get(this.players[index]?.id);
    if (!target) return;
    target.moveX = input.moveX;
    target.moveY = input.moveY;
    target.shieldPressed ||= input.shieldPressed;
    target.dashPressed ||= input.dashPressed;
    target.jumpPressed ||= input.jumpPressed;
  }

  public startMatch(palette: AvatarPalette, name: string, guests: {name:string; palette:number}[] = []): void {
    this.remotes.clear();
    this.input = { moveX:0, moveY:0, dashPressed:false, jumpPressed:false, shieldPressed:false };
    arcadeAudio.unlock();
    arcadeAudio.uiClick();

    this.playerPalette = palette;
    this.playerName = playerName(name) || 'ANDA';
    this.roundsCleared = 0;
    this.optimalDecisions = 0;
    this.totalDecisions = 0;
    this.probabilitiesBeaten = 0;
    this.shieldSaved = false;
    this.eliminatedOrderCount = 0;
    this.humanEliminationDelay = -1;
    this.currentAnalisis = null;
    this.finalStats = null;
    this.pendingGameOverAfterAnalisis = false;
    this.particles = [];
    this.floatingTexts = [];
    this.laserBeams = [];
    this.drops = [];

    // The host takes slot one. Guests fill the next slots before any bots.
    this.players = [];
    this.players.push(
      this.createPlayer({
        id: 'human',
        name: this.playerName,
        isHuman: true,
        palette: this.playerPalette,
        x: ARENA_WIDTH / 2,
        y: R1_START_Y,
        aiType: 'smart',
      })
    );

    const personalities: AIPersonality[] = [
      'smart', 'smart', 'smart', 'smart', 'smart', 'smart', 'smart',
      'trapped', 'trapped', 'trapped', 'trapped', 'trapped', 'trapped', 'trapped',
      'random', 'random', 'random', 'random', 'random',
    ];

    for (let i = 0; i < TOTAL_PLAYERS - 1; i++) {
      const guest = guests[i];
      const botPal = AVATAR_PALETTES[guest?.palette ?? (i + 1) % AVATAR_PALETTES.length];
      if (guest) this.remotes.set(`bot-${i}`, {...this.input});
      this.players.push(
        this.createPlayer({
          id: `bot-${i}`,
          name: guest ? playerName(guest.name) : BOT_NAMES[i % BOT_NAMES.length],
          isHuman: !!guest,
          palette: botPal,
          x: 200 + Math.random() * (ARENA_WIDTH - 400),
          y: R1_START_Y - 25 + Math.random() * 65,
          aiType: personalities[i],
        })
      );
    }

    this.screen = 'playing';
    this.initRound1();
    this.emitHud();
  }

  public skipAnalisis(): void {
    if (this.screen !== 'analisis') return;
    arcadeAudio.uiClick();
    this.finishAnalisisTransition();
  }

  private createPlayer(opts: {
    id: string;
    name: string;
    isHuman: boolean;
    palette: AvatarPalette;
    x: number;
    y: number;
    aiType: AIPersonality;
  }): PlayerEntity {
    return {
      id: opts.id,
      name: opts.name,
      isHuman: opts.isHuman,
      palette: opts.palette,
      x: opts.x,
      y: opts.y,
      z: 0,
      vx: 0,
      vy: 0,
      vz: 0,
      radius: 17,
      facingX: 0,
      facingY: -1,
      stridePhase: Math.random() * Math.PI * 2,
      squish: 1,
      alive: true,
      eliminatedAt: 0,
      eliminationRank: 0,
      eliminationReason: '',
      finishedRound1: false,
      dashCooldown: 0,
      dashTimer: 0,
      dashDirX: 0,
      dashDirY: -1,
      shieldCharges: opts.isHuman ? 1 : 0,
      shieldActive: false,
      shieldTimer: 0,
      stunTimer: 0,
      knockoutAnim: 0,
      spinAngle: 0,
      currentBridge: -1,
      lastCheckedRow: -1,
      chosenBridge: -1,
      chosenZone: -1,
      laserTargeted: false,
      laserHitTime: 0,
      laserHitResolved: false,
      crowns: 0,
      smokeHits: 0,
      spins: [0,0,0],
      aiType: opts.aiType,
      aiTargetX: opts.x,
      aiTargetY: opts.y,
      aiDecisionTimer: 0,
      aiChosenBridge: -1,
      aiChosenZone: -1,
      aiTargetMachine: -1,
      aiReactionOffset: 0.12 + Math.random() * 0.45,
    };
  }

  private getHuman(): PlayerEntity | undefined {
    return this.players.find((p) => p.isHuman);
  }

  public getAliveCount(): number {
    let c = 0;
    for (const p of this.players) {
      if (p.alive) c++;
    }
    return c;
  }

  // ============================================================
  // ROUND INITIALIZERS
  // ============================================================

  private initRound1(): void {
    this.round = 1;
    this.subPhase = 'intro';
    this.subPhaseTimer = 2.4;
    this.timer = 15.0;
    this.lastBeepSec = -1;
    this.introBanner = 'LIHAT PAPAN TANDA PELUANG!';
    this.bridges = generateRound1Bridges();
    this.zones = [];
    this.machines = [];
    this.drops = [];
    this.laserBeams = [];
    this.humanEliminationDelay = -1;

    const bestIdx = getBestBridgeIndex(this.bridges);
    const trapIdx = getTrapBridgeIndex(this.bridges);

    // Position all 20 players cleanly on start platform
    const startingOrder = [4,3,5,2,6,1,7,0,8];
    this.players.forEach((p, idx) => {
      if (!p.alive) return;
      // Leave room above each runner for a complete name tag at the start.
      const front = idx < startingOrder.length;
      p.x = front ? 180 + startingOrder[idx]*110 : 170 + (idx-9)*90;
      p.y = front ? 662 : 746;
      p.z = 0;
      p.vx = 0;
      p.vy = 0;
      p.vz = 0;
      p.facingX = 0;
      p.facingY = -1;
      p.currentBridge = -1;
      p.lastCheckedRow = -1;
      p.chosenBridge = -1;
      p.finishedRound1 = false;
      p.dashCooldown = 0;
      p.dashTimer = 0;
      p.stunTimer = 0;
      p.knockoutAnim = 0;

      // Assign bot bridge choice
      if (!p.isHuman) {
        if (p.aiType === 'smart') {
          p.aiChosenBridge = Math.random() < 0.82 ? bestIdx : Math.floor(Math.random() * 3);
        } else if (p.aiType === 'trapped') {
          p.aiChosenBridge = Math.random() < 0.78 ? trapIdx : Math.floor(Math.random() * 3);
        } else {
          p.aiChosenBridge = Math.floor(Math.random() * 3);
        }
        const br = this.bridges[p.aiChosenBridge];
        p.aiTargetX = br.x + 36 + Math.random() * (br.width - 72);
        p.aiTargetY = R1_FINISH_Y + (Math.random() - 0.5) * 45;
      }
    });

    this.camX = ARENA_WIDTH / 2;
    this.camY = 455;
    arcadeAudio.countdownBeep(false);
  }

  private initRound2(): void {
    this.round = 2;
    this.subPhase = 'intro';
    this.subPhaseTimer = 1.6;
    this.timer = 7.0;
    this.lastBeepSec = -1;
    this.introBanner = 'KIRA PELUANG SELAMAT: P(A\') = 1 − P(A)!';
    this.bridges = [];
    this.zones = generateRound2Zones();
    this.machines = [];
    this.drops = [];
    this.laserBeams = [];
    this.humanEliminationDelay = -1;

    const safestIdx = getSafestZoneIndex(this.zones);
    const midX = (R2_ARENA_LEFT + R2_ARENA_RIGHT) / 2;
    const midY = (R2_ARENA_TOP + R2_ARENA_BOTTOM) / 2;

    // Find worst zone (highest laserProb) to fool trapped bots
    let worstIdx = 0;
    for (let i = 1; i < this.zones.length; i++) {
      if (this.zones[i].laserProb > this.zones[worstIdx].laserProb) worstIdx = i;
    }

    const aliveList = this.players.filter((p) => p.alive);
    aliveList.forEach((p, idx) => {
      // Space runners along the central cross, clear of the four fractions.
      if (idx < 9) {
        p.x = midX + Math.ceil(idx/2) * (idx%2 ? -108 : 108);
        p.y = midY;
      } else {
        p.x = midX + (idx%2 ? -54 : 54);
        p.y = midY + [-88,88,-176,176,-252,260][Math.floor((idx-9)/2)];
      }
      p.z = 0;
      p.vx = 0;
      p.vy = 0;
      p.vz = 0;
      p.dashCooldown = 0;
      p.dashTimer = 0;
      p.stunTimer = 0;
      p.knockoutAnim = 0;
      p.chosenZone = -1;
      p.laserTargeted = false;
      p.laserHitResolved = false;

      if (!p.isHuman) {
        if (p.aiType === 'smart') {
          p.aiChosenZone = Math.random() < 0.85 ? safestIdx : Math.floor(Math.random() * 4);
        } else if (p.aiType === 'trapped') {
          // Fooled into picking high numerator / big fraction (highest laser chance!)
          p.aiChosenZone = Math.random() < 0.65 ? worstIdx : Math.floor(Math.random() * 4);
        } else {
          p.aiChosenZone = Math.floor(Math.random() * 4);
        }
        const z = this.zones[p.aiChosenZone];
        p.aiTargetX = z.x + 55 + Math.random() * (z.width - 110);
        p.aiTargetY = z.y + 55 + Math.random() * (z.height - 110);
        p.aiDecisionTimer = 0.25 + Math.random() * 1.1;
      }
    });

    this.camX = midX;
    this.camY = midY;
    arcadeAudio.countdownBeep(false);
  }

  private initRound3(): void {
    this.round = 3;
    this.subPhase = 'intro';
    this.subPhaseTimer = 2.0;
    this.timer = 25.0;
    this.lastBeepSec = -1;
    this.introBanner = 'BACA CARTA & KUMPUL MAHKOTA TERBANYAK!';
    this.bridges = [];
    this.zones = [];
    this.laserBeams = [];
    this.machines = generateRound3Machines();
    this.drops = [];
    this.playerMachineTriggers = [0, 0, 0];
    this.humanEliminationDelay = -1;

    const aliveList = this.players.filter((p) => p.alive);
    const centerX = (R3_ARENA_LEFT + R3_ARENA_RIGHT) / 2;

    aliveList.forEach((p, idx) => {
      const slot=idx<9?idx:idx-9;
      p.x = centerX + Math.ceil(slot/2) * (slot%2 ? -1 : 1) * (idx<9 ? 108 : 90);
      p.y = idx<9 ? 608 : 697;
      p.z = 0;
      p.vx = 0;
      p.vy = 0;
      p.vz = 0;
      p.facingX = 0;
      p.facingY = -1;
      p.crowns = 0;
      p.smokeHits = 0;
      p.dashCooldown = 0;
      p.dashTimer = 0;
      p.stunTimer = 0;
      p.knockoutAnim = 0;
      p.aiTargetMachine = -1;
      p.aiDecisionTimer = 0.2 + Math.random() * 0.5;
    });

    this.camX = centerX;
    this.camY = 445;
    arcadeAudio.countdownBeep(false);
  }

  // ============================================================
  // MAIN 60 FPS UPDATE LOOP
  // ============================================================

  public update(dtRaw: number): void {
    const dt = Math.min(dtRaw, 0.05);
    this.worldTime += dt;

    // Decay screen shake & flash
    if (this.shakeTime > 0) {
      this.shakeTime = Math.max(0, this.shakeTime - dt);
    }
    if (this.flashAlpha > 0) {
      this.flashAlpha = Math.max(0, this.flashAlpha - dt * 2.8);
    }

    this.updateParticles(dt);
    this.updateFloatingTexts(dt);

    if (this.screen === 'menu') {
      this.updateMenuDemo(dt);
      return;
    }

    if (this.screen === 'analisis') {
      this.analisisTimer -= dt;
      this.spawnAmbientConfetti(dt, 0.25);
      if (this.analisisTimer <= 0) {
        this.finishAnalisisTransition();
      }
      this.emitHudThrottled(dt);
      return;
    }

    if (this.screen === 'gameover') {
      if (this.finalStats?.isChampion) {
        this.spawnAmbientConfetti(dt, 1.5);
      }
      this.updateKnockoutPlayers(dt);
      return;
    }

    // Active gameplay screen
    this.spawnAmbientConfetti(dt, this.round === 3 ? 0.55 : 0.2);

    if (this.humanEliminationDelay > 0) {
      this.humanEliminationDelay -= dt;
      if (this.humanEliminationDelay <= 0) {
        this.enterEliminationGameOver();
        return;
      }
    }

    // Update subphase transitions
    if (this.subPhase === 'intro') {
      this.subPhaseTimer -= dt;
      const ceilSec = Math.ceil(this.subPhaseTimer);
      if (ceilSec !== this.lastBeepSec && ceilSec >= 1 && ceilSec <= 3) {
        this.lastBeepSec = ceilSec;
        arcadeAudio.countdownBeep(false);
      }
      if (this.round === 1) {
        this.introBanner =
          this.subPhaseTimer > 1.0
            ? 'LIHAT PAPAN TANDA PELUANG!'
            : 'SEDIA... LARI!';
      }
      if (this.subPhaseTimer <= 0) {
        this.subPhase = 'active';
        this.lastBeepSec = -1;
        this.introBanner = '';
        arcadeAudio.roundStart();
        this.emitHud();
      }
    } else if (this.subPhase === 'active') {
      this.timer = Math.max(0, this.timer - dt);
      const sec = Math.ceil(this.timer);
      if (sec !== this.lastBeepSec && sec <= 5 && sec >= 1) {
        this.lastBeepSec = sec;
        arcadeAudio.countdownBeep(sec <= 3);
      }

      if (this.timer <= 0) {
        this.beginRoundResolving();
      }
    } else if (this.subPhase === 'resolving') {
      this.subPhaseTimer -= dt;
      if (this.round === 2) {
        this.updateRound2Resolving(dt);
      }
      if (this.subPhaseTimer <= 0) {
        this.completeRoundResolving();
        return;
      }
    }

    // Process players
    this.updatePlayers(dt);
    this.resolvePlayerCollisions();

    // Round-specific world updates
    if (this.round === 1) {
      this.updateRound1World(dt);
    } else if (this.round === 2) {
      this.updateRound2World(dt);
    } else if (this.round === 3) {
      this.updateRound3World(dt);
    }

    // Consume one-shot button presses
    this.input.dashPressed = false;
    this.input.jumpPressed = false;
    this.input.shieldPressed = false;
    for (const controls of this.remotes.values()) {
      controls.dashPressed = controls.jumpPressed = controls.shieldPressed = false;
    }

    // Smooth camera follow
    this.updateCamera(dt);

    // Emit HUD at smooth cadence
    this.emitHudThrottled(dt);
  }

  private updateMenuDemo(dt: number): void {
    this.spawnAmbientConfetti(dt, 0.6);
    for (const p of this.players) {
      p.stridePhase += dt * 11;
      p.y -= 75 * dt;
      if (p.y < R1_BRIDGE_TOP_Y - 20) {
        const b = this.bridges[Math.floor(Math.random() * 3)];
        p.x = b.x + 35 + Math.random() * (b.width - 70);
        p.y = R1_BRIDGE_BOTTOM_Y + 70 + Math.random() * 40;
      }
      // Occasional playful hop
      if (p.z <= 0 && Math.random() < dt * 0.4) {
        p.vz = 260;
      }
      if (p.z > 0 || p.vz > 0) {
        p.z += p.vz * dt;
        p.vz -= GRAVITY * dt;
        if (p.z < 0) {
          p.z = 0;
          p.vz = 0;
        }
      }
    }
  }

  private updateKnockoutPlayers(dt: number): void {
    for (const p of this.players) {
      if (p.knockoutAnim > 0) {
        p.knockoutAnim = Math.max(0, p.knockoutAnim - dt);
        p.x += p.vx * dt;
        p.y += p.vy * dt;
        p.z += p.vz * dt;
        p.vz -= GRAVITY * 0.72 * dt;
        p.spinAngle += dt * 14;
      }
    }
  }

  // ============================================================
  // PLAYER & BOT MOVEMENT + ACTIONS
  // ============================================================

  private updatePlayers(dt: number): void {
    const canMove =
      this.subPhase === 'active' ||
      (this.subPhase === 'intro' && this.round === 1) ||
      (this.subPhase === 'resolving' && this.round !== 2);

    for (const p of this.players) {
      if (!p.alive) {
        if (p.knockoutAnim > 0) {
          p.knockoutAnim = Math.max(0, p.knockoutAnim - dt);
          p.x += p.vx * dt;
          p.y += p.vy * dt;
          p.z += p.vz * dt;
          p.vz -= GRAVITY * 0.72 * dt;
          p.spinAngle += dt * 14;
        }
        continue;
      }

      // Timers
      if (p.dashCooldown > 0) p.dashCooldown = Math.max(0, p.dashCooldown - dt);
      if (p.dashTimer > 0) p.dashTimer = Math.max(0, p.dashTimer - dt);
      if (p.stunTimer > 0) p.stunTimer = Math.max(0, p.stunTimer - dt);
      if (p.squish < 1) p.squish = Math.min(1, p.squish + dt * 4.5);

      // Shield timer decays only during active phase (so shield popped before R2 laser sweep stays on!)
      if (p.shieldActive && this.subPhase === 'active') {
        p.shieldTimer -= dt;
        if (p.shieldTimer <= 0) {
          p.shieldActive = false;
          p.shieldTimer = 0;
        }
      }

      // Vertical jump physics
      if (p.z > 0 || p.vz > 0) {
        p.z += p.vz * dt;
        p.vz -= GRAVITY * dt;
        if (p.z <= 0) {
          p.z = 0;
          p.vz = 0;
          p.squish = 0.82;
        }
      }

      let moveX = 0;
      let moveY = 0;

      if (p.isHuman) {
        const controls = this.remotes.get(p.id) ?? this.input;
        // Shield activation
        if (
          controls.shieldPressed &&
          this.subPhase === 'active' &&
          p.shieldCharges > 0 &&
          !p.shieldActive &&
          p.stunTimer <= 0
        ) {
          p.shieldCharges -= 1;
          p.shieldActive = true;
          p.shieldTimer = SHIELD_DURATION;
          arcadeAudio.shieldActivate();
          this.spawnRing(p.x, p.y, '#38bdf8', 58);
          this.spawnSparkBurst(p.x, p.y, 14, '#67e8f9');
          this.addFloatingText('PERISAI AKTIF!', p.x, p.y - 34, '#38bdf8', 1.15);
          this.emitHud();
        }

        // Jump
        if (controls.jumpPressed && p.z === 0 && p.stunTimer <= 0 && canMove) {
          p.vz = PLAYER_JUMP_VELOCITY;
          p.squish = 1.18;
          arcadeAudio.jump();
          this.spawnDustPuff(p.x, p.y, 5);
        }

        if (canMove && p.stunTimer <= 0) {
          moveX = controls.moveX;
          moveY = controls.moveY;
          const mag = Math.hypot(moveX, moveY);
          if (mag > 1) {
            moveX /= mag;
            moveY /= mag;
          }

          // Dash
          if (controls.dashPressed && p.dashCooldown <= 0 && this.subPhase === 'active') {
            const dx = mag > 0.1 ? moveX : p.facingX;
            const dy = mag > 0.1 ? moveY : p.facingY;
            const dLen = Math.hypot(dx, dy) || 1;
            p.dashDirX = dx / dLen;
            p.dashDirY = dy / dLen;
            p.dashTimer = PLAYER_DASH_DURATION;
            p.dashCooldown = PLAYER_DASH_COOLDOWN;
            p.squish = 0.84;
            arcadeAudio.dash();
            this.spawnSparkBurst(p.x, p.y, 10, '#22d3ee');
            this.addFloatingText('DASH!', p.x, p.y - 26, '#22d3ee', 0.9);
          }
        }
      } else {
        // AI Movement
        if (canMove && p.stunTimer <= 0) {
          const aiDir = this.computeBotDirection(p, dt);
          moveX = aiDir.x;
          moveY = aiDir.y;
        }
      }

      // Apply velocity
      const speedMul = this.subPhase === 'resolving' && this.round === 2 ? 0.18 : 1.0;

      if (p.dashTimer > 0) {
        p.vx = p.dashDirX * PLAYER_DASH_SPEED;
        p.vy = p.dashDirY * PLAYER_DASH_SPEED;
        if (Math.random() < 0.75) {
          this.particles.push({
            kind: 'trail',
            x: p.x,
            y: p.y,
            z: p.z + 10,
            vx: 0,
            vy: 0,
            vz: 0,
            size: 13,
            color: p.palette.accent,
            alpha: 0.55,
            life: 0.22,
            maxLife: 0.22,
            rotation: 0,
            vRot: 0,
          });
        }
      } else if (p.stunTimer > 0) {
        p.vx *= Math.pow(0.05, dt);
        p.vy *= Math.pow(0.05, dt);
      } else {
        const targetVx = moveX * PLAYER_BASE_SPEED * speedMul * (p.isHuman ? 1.04 : 0.92);
        const targetVy = moveY * PLAYER_BASE_SPEED * speedMul * (p.isHuman ? 1.04 : 0.92);
        const accel = 1 - Math.exp(-15 * dt);
        p.vx += (targetVx - p.vx) * accel;
        p.vy += (targetVy - p.vy) * accel;
      }

      const prevX = p.x;
      const prevY = p.y;
      p.x += p.vx * dt;
      p.y += p.vy * dt;

      const moveSpeed = Math.hypot(p.vx, p.vy);
      if (moveSpeed > 22) {
        p.facingX = p.vx / moveSpeed;
        p.facingY = p.vy / moveSpeed;
        p.stridePhase += dt * (8 + moveSpeed * 0.032);
      }

      // Constrain to arena bounds for current round
      this.constrainPlayerToArena(p, prevX, prevY);
    }
  }

  private computeBotDirection(p: PlayerEntity, dt: number): { x: number; y: number } {
    if (this.subPhase === 'intro') {
      // Keep the two starting rows readable during the countdown.
      return { x: 0, y: 0 };
    }

    if (this.round === 1) {
      if (p.finishedRound1) {
        // Celebrate gently on finish deck
        if (p.z === 0 && Math.random() < dt * 1.1) p.vz = 240;
        const dx = p.aiTargetX - p.x;
        const dy = R1_FINISH_Y - 12 - p.y;
        const d = Math.hypot(dx, dy);
        return d > 18 ? { x: (dx / d) * 0.5, y: (dy / d) * 0.5 } : { x: 0, y: 0 };
      }

      const br = this.bridges[p.aiChosenBridge] ?? this.bridges[1];
      let tx = p.aiTargetX;
      let ty = R1_FINISH_Y;

      // If still on start deck and not lined up with chosen bridge, line up first!
      if (p.y > R1_BRIDGE_BOTTOM_Y + 6) {
        tx = Math.max(br.x + 30, Math.min(br.x + br.width - 30, p.aiTargetX));
        const alignDist = Math.abs(p.x - tx);
        ty = alignDist > 42 ? R1_BRIDGE_BOTTOM_Y + 30 : R1_FINISH_Y;
      }

      // Occasional bot dash on bridge
      if (
        p.dashCooldown <= 0 &&
        p.y < R1_BRIDGE_BOTTOM_Y &&
        p.y > R1_BRIDGE_TOP_Y + 40 &&
        Math.random() < dt * 0.35
      ) {
        p.dashDirX = 0;
        p.dashDirY = -1;
        p.dashTimer = PLAYER_DASH_DURATION * 0.85;
        p.dashCooldown = PLAYER_DASH_COOLDOWN * 1.5;
      }

      const dx = tx - p.x;
      const dy = ty - p.y;
      const dist = Math.hypot(dx, dy) || 1;
      return { x: dx / dist, y: dy / dist };
    }

    if (this.round === 2) {
      p.aiDecisionTimer -= dt;
      if (p.aiDecisionTimer > 0) {
        return { x: 0, y: 0 };
      }

      const dx = p.aiTargetX - p.x;
      const dy = p.aiTargetY - p.y;
      const dist = Math.hypot(dx, dy);
      if (dist < 16) return { x: 0, y: 0 };

      // Late panic dash if running out of time
      if (this.timer < 2.2 && dist > 100 && p.dashCooldown <= 0 && Math.random() < dt * 2.0) {
        p.dashDirX = dx / dist;
        p.dashDirY = dy / dist;
        p.dashTimer = PLAYER_DASH_DURATION * 0.85;
        p.dashCooldown = PLAYER_DASH_COOLDOWN * 1.5;
      }
      return { x: dx / dist, y: dy / dist };
    }

    if (this.round === 3) {
      // 1. Dodge nearby ticking smoke bombs (especially smart bots)
      for (const drop of this.drops) {
        if (!drop.done && drop.type === 'bomb' && drop.z < 40) {
          const dist = Math.hypot(p.x - drop.x, p.y - drop.y);
          if (dist < 82 && (p.aiType === 'smart' || Math.random() < 0.45)) {
            const awayX = (p.x - drop.x) / (dist || 1);
            const awayY = (p.y - drop.y) / (dist || 1);
            if (p.dashCooldown <= 0 && dist < 52 && p.aiType === 'smart') {
              p.dashDirX = awayX;
              p.dashDirY = awayY;
              p.dashTimer = PLAYER_DASH_DURATION * 0.8;
              p.dashCooldown = PLAYER_DASH_COOLDOWN * 1.4;
            }
            return { x: awayX, y: awayY };
          }
        }
      }

      // 2. Grab nearby dropped gold crowns!
      let nearestCrown: GachaDrop | null = null;
      let nearestCrownDist = 230;
      for (const drop of this.drops) {
        if (!drop.done && drop.type === 'crown') {
          const d = Math.hypot(drop.x - p.x, drop.y - p.y);
          if (d < nearestCrownDist) {
            nearestCrownDist = d;
            nearestCrown = drop;
          }
        }
      }
      if (nearestCrown) {
        const dx = nearestCrown.x - p.x;
        const dy = nearestCrown.y - p.y;
        const d = Math.hypot(dx, dy) || 1;
        if (p.aiType === 'smart' && p.dashCooldown <= 0 && d > 75 && d < 170 && Math.random() < dt * 2.5) {
          p.dashDirX = dx / d;
          p.dashDirY = dy / d;
          p.dashTimer = PLAYER_DASH_DURATION * 0.85;
          p.dashCooldown = PLAYER_DASH_COOLDOWN * 1.3;
        }
        return { x: dx / d, y: dy / d };
      }

      // 3. Pick a machine based on AI personality + live experimental probability!
      p.aiDecisionTimer -= dt;
      if (p.aiTargetMachine < 0 || p.aiDecisionTimer <= 0) {
        p.aiDecisionTimer = 1.6 + Math.random() * 2.2;
        if (p.aiType === 'smart') {
          let bestM = 0;
          let bestRate = -1;
          for (const m of this.machines) {
            const r = getMachineExperimentalRate(m).rate;
            if (r > bestRate) {
              bestRate = r;
              bestM = m.id;
            }
          }
          p.aiTargetMachine = Math.random() < 0.85 ? bestM : Math.floor(Math.random() * 3);
        } else if (p.aiType === 'trapped') {
          p.aiTargetMachine = Math.floor(Math.random() * 3);
        } else {
          p.aiTargetMachine = Math.floor(Math.random() * 3);
        }
      }

      const m = this.machines[p.aiTargetMachine] ?? this.machines[0];
      const tx = m.x + Math.sin(this.worldTime * 1.7 + p.stridePhase * 0.1) * 20;
      const ty = m.padY + 6;
      const dx = tx - p.x;
      const dy = ty - p.y;
      const dist = Math.hypot(dx, dy);
      if (dist < 18) return { x: 0, y: 0 };
      return { x: dx / dist, y: dy / dist };
    }

    return { x: 0, y: 0 };
  }

  private constrainPlayerToArena(p: PlayerEntity, prevX: number, _prevY: number): void {
    const r = p.radius;

    if (this.round === 1) {
      // Start gate barrier during intro
      if (this.subPhase === 'intro' && p.y < R1_BRIDGE_BOTTOM_Y + 18) {
        p.y = R1_BRIDGE_BOTTOM_Y + 18;
      }

      // Outer stadium bounds
      p.x = Math.max(135 + r, Math.min(ARENA_WIDTH - 135 - r, p.x));
      p.y = Math.max(142 + r, Math.min(770 - r, p.y));

      // Inside bridge vertical span: constrain within chosen bridge's neon rails!
      if (p.y < R1_BRIDGE_BOTTOM_Y && p.y > R1_BRIDGE_TOP_Y) {
        let onBridge: BridgeData | null = null;
        for (const b of this.bridges) {
          if (prevX >= b.x - 4 && prevX <= b.x + b.width + 4) {
            onBridge = b;
            break;
          }
        }
        if (!onBridge) {
          // Tried to walk straight into the gap between bridges from start/finish platform
          if (_prevY >= R1_BRIDGE_BOTTOM_Y) {
            p.y = R1_BRIDGE_BOTTOM_Y;
          } else if (_prevY <= R1_BRIDGE_TOP_Y) {
            p.y = R1_BRIDGE_TOP_Y;
          } else {
            // Snap to nearest bridge
            let nearest = this.bridges[0];
            let bestDist = Infinity;
            for (const b of this.bridges) {
              const cx = b.x + b.width / 2;
              const d = Math.abs(p.x - cx);
              if (d < bestDist) {
                bestDist = d;
                nearest = b;
              }
            }
            onBridge = nearest;
          }
        }

        if (onBridge) {
          p.currentBridge = onBridge.id;
          p.x = Math.max(onBridge.x + r + 8, Math.min(onBridge.x + onBridge.width - r - 8, p.x));
        }
      } else {
        p.currentBridge = -1;
      }
      return;
    }

    if (this.round === 2) {
      p.x = Math.max(R2_ARENA_LEFT + r + 6, Math.min(R2_ARENA_RIGHT - r - 6, p.x));
      p.y = Math.max(R2_ARENA_TOP + r + 6, Math.min(R2_ARENA_BOTTOM - r - 6, p.y));
      return;
    }

    if (this.round === 3) {
      p.x = Math.max(R3_ARENA_LEFT + r + 8, Math.min(R3_ARENA_RIGHT - r - 8, p.x));
      p.y = Math.max(R3_ARENA_TOP + r + 8, Math.min(R3_ARENA_BOTTOM - r - 8, p.y));

      // Solid collision with Gacha machine bodies (so players run around & onto the glowing front pad)
      for (const m of this.machines) {
        const dx = p.x - m.x;
        const dy = p.y - (m.y + 8);
        const minDist = 54 + r;
        const dist = Math.hypot(dx, dy);
        if (dist < minDist && dist > 0.001) {
          const push = minDist - dist;
          p.x += (dx / dist) * push;
          p.y += (dy / dist) * push;
        }
      }
    }
  }

  private resolvePlayerCollisions(): void {
    const list = this.players;
    for (let i = 0; i < list.length; i++) {
      const a = list[i];
      if (!a.alive) continue;
      for (let j = i + 1; j < list.length; j++) {
        const b = list[j];
        if (!b.alive) continue;
        // Jumping players can hop partially over bumps
        if (Math.abs(a.z - b.z) > 28) continue;

        const dx = b.x - a.x;
        const dy = b.y - a.y;
        const minDist = a.radius + b.radius - 2;
        const distSq = dx * dx + dy * dy;
        if (distSq < minDist * minDist && distSq > 0.0001) {
          const dist = Math.sqrt(distSq);
          const overlap = (minDist - dist) * 0.5;
          const nx = dx / dist;
          const ny = dy / dist;

          a.x -= nx * overlap;
          a.y -= ny * overlap;
          b.x += nx * overlap;
          b.y += ny * overlap;

          // Playful Fall Guys bump impulse
          const impulse = a.dashTimer > 0 || b.dashTimer > 0 ? 115 : 38;
          a.vx -= nx * impulse;
          a.vy -= ny * impulse;
          b.vx += nx * impulse;
          b.vy += ny * impulse;

          if (a.isHuman || b.isHuman) {
            arcadeAudio.bump();
            a.squish = Math.min(a.squish, 0.9);
            b.squish = Math.min(b.squish, 0.9);
          }
        }
      }
    }
  }

  // ============================================================
  // ROUND 1 WORLD: BRIDGE STEPPING & PROBABILITY ROLLS
  // ============================================================

  private updateRound1World(dt: number): void {
    // Decay tile flashes
    for (const b of this.bridges) {
      for (const t of b.tiles) {
        if (t.flashTimer > 0) {
          t.flashTimer = Math.max(0, t.flashTimer - dt);
        }
      }
    }

    if (this.subPhase !== 'active') return;

    const rowHeight = (R1_BRIDGE_BOTTOM_Y - R1_BRIDGE_TOP_Y) / R1_ROWS_COUNT;
    let aliveCount = 0;
    let finishedCount = 0;

    for (const p of this.players) {
      if (!p.alive) continue;
      aliveCount++;

      // Check finish platform reached!
      if (!p.finishedRound1 && p.y <= R1_BRIDGE_TOP_Y - 6) {
        p.finishedRound1 = true;
        if (p.isHuman) {
          arcadeAudio.finishPlatform();
          this.spawnConfettiBurst(p.x, p.y, 26);
          this.addFloatingText('LAYAK KE PUSINGAN 2!', p.x, p.y - 36, '#facc15', 1.2);
        } else {
          this.spawnSparkBurst(p.x, p.y, 8, '#facc15');
        }
      }

      if (p.finishedRound1) {
        finishedCount++;
        continue;
      }

      // Check if player stepped onto a new bridge tile row
      if (p.currentBridge >= 0 && p.y < R1_BRIDGE_BOTTOM_Y - 10 && p.y > R1_BRIDGE_TOP_Y + 4) {
        const bridge = this.bridges[p.currentBridge];
        const progressFromBottom = R1_BRIDGE_BOTTOM_Y - p.y;
        const rowIdx = Math.min(
          R1_ROWS_COUNT - 1,
          Math.max(0, Math.floor(progressFromBottom / rowHeight))
        );

        if (rowIdx > p.lastCheckedRow) {
          p.lastCheckedRow = rowIdx;
          p.chosenBridge = bridge.id;

          const colIdx = p.x < bridge.x + bridge.width / 2 ? 0 : 1;
          const tile = bridge.tiles.find((t) => t.row === rowIdx && t.col === colIdx);

          // REAL PROBABILITY ROLL: P(Selamat) = safeCount / totalCount
          const isSafe = Math.random() < bridge.safeProb;

          if (isSafe) {
            if (tile) {
              tile.state = 'safe';
              tile.flashTimer = 0.85;
            }
            arcadeAudio.tileSafe(p.isHuman);
            this.spawnSparkBurst(p.x, p.y, p.isHuman ? 10 : 4, '#34d399');
            if (p.isHuman) {
              this.probabilitiesBeaten++;
              this.addFloatingText('SELAMAT!', p.x, p.y - 30, '#34d399', 1.0);
            }
          } else {
            // HIT A BOMB!
            if (tile) {
              tile.state = 'bomb';
              tile.flashTimer = 1.25;
            }
            this.spawnComicBombExplosion(p.x, p.y);

            if (p.shieldActive) {
              // Perisai blocks bomb!
              p.shieldActive = false;
              p.shieldTimer = 0;
              p.vz = 260;
              this.shieldSaved = true;
              arcadeAudio.shieldBlock();
              this.triggerShake(10, 0.25);
              this.triggerFlash('#38bdf8', 0.35);
              this.spawnRing(p.x, p.y, '#38bdf8', 75);
              this.addFloatingText('PERISAI SELAMATKAN!', p.x, p.y - 38, '#38bdf8', 1.25);
              this.emitHud();
            } else {
              arcadeAudio.bombBounce(p.isHuman);
              if (p.isHuman) {
                this.triggerShake(18, 0.45);
                this.triggerFlash('#fb923c', 0.42);
              } else {
                this.triggerShake(5, 0.18);
              }
              this.addFloatingText('BOOM!', p.x, p.y - 34, '#facc15', p.isHuman ? 1.35 : 0.95);
              this.eliminatePlayer(p, `Terkena bom di ${bridge.label}`);
            }
          }
        }
      }
    }

    // If every alive player already reached finish platform, jump quickly to resolving!
    if (aliveCount > 0 && finishedCount === aliveCount && this.humanEliminationDelay < 0) {
      this.timer = 0;
      this.beginRoundResolving();
    }
  }

  // ============================================================
  // ROUND 2 WORLD: LASER ZONES & SWEEPING BARRAGE
  // ============================================================

  private updateRound2World(dt: number): void {
    for (const z of this.zones) {
      if (z.hitFlash > 0) z.hitFlash = Math.max(0, z.hitFlash - dt * 2.2);
    }
    for (let i = this.laserBeams.length - 1; i >= 0; i--) {
      this.laserBeams[i].life -= dt;
      if (this.laserBeams[i].life <= 0) {
        this.laserBeams.splice(i, 1);
      }
    }
  }

  private getZoneAtPoint(x: number, y: number): number {
    for (const z of this.zones) {
      if (x >= z.x && x <= z.x + z.width && y >= z.y && y <= z.y + z.height) {
        return z.id;
      }
    }
    return -1; // Standing on center divider!
  }

  private startRound2Resolving(): void {
    arcadeAudio.laserCharge();
    this.introBanner = 'LASER MENGIMBAS!';

    for (const p of this.players) {
      if (!p.alive) continue;
      const zIdx = this.getZoneAtPoint(p.x, p.y);
      p.chosenZone = zIdx;
      const hitProb = zIdx >= 0 ? this.zones[zIdx].laserProb : 0.85;
      p.laserTargeted = Math.random() < hitProb;
      p.laserHitTime = 0.45 + Math.random() * 1.1;
      p.laserHitResolved = false;
    }

    // Visual sweeping laser beams scaled proportionally to each zone's exact P(Laser)!
    for (const z of this.zones) {
      const beamCount = Math.max(2, Math.round(z.laserProb * 10));
      for (let i = 0; i < beamCount; i++) {
        const vertical = i % 2 === 0;
        const t = (i + 0.5) / beamCount;
        this.laserBeams.push({
          x1: vertical ? z.x + z.width * t : z.x,
          y1: vertical ? z.y : z.y + z.height * t,
          x2: vertical ? z.x + z.width * t : z.x + z.width,
          y2: vertical ? z.y + z.height : z.y + z.height * t,
          color: z.colorHex,
          width: 4 + z.laserProb * 6,
          life: 1.9 + Math.random() * 0.4,
          maxLife: 2.3,
        });
      }
      z.hitFlash = Math.min(1, z.laserProb + 0.2);
    }
  }

  private updateRound2Resolving(_dt: number): void {
    const elapsed = 2.6 - this.subPhaseTimer;

    for (const p of this.players) {
      if (!p.alive || p.laserHitResolved) continue;
      if (elapsed >= p.laserHitTime) {
        p.laserHitResolved = true;
        const zone = p.chosenZone >= 0 ? this.zones[p.chosenZone] : null;
        const zoneName = zone ? zone.name : 'Garisan Tengah';

        if (p.laserTargeted) {
          // Spawn direct targeted laser strike from top stadium emitter
          this.laserBeams.push({
            x1: p.x + (Math.random() - 0.5) * 140,
            y1: R2_ARENA_TOP - 90,
            x2: p.x,
            y2: p.y,
            color: '#ff2e63',
            width: 12,
            life: 0.45,
            maxLife: 0.45,
            targetPlayerId: p.id,
          });
          arcadeAudio.laserZap();

          if (p.shieldActive) {
            p.shieldActive = false;
            p.shieldTimer = 0;
            this.shieldSaved = true;
            arcadeAudio.shieldBlock();
            this.triggerShake(11, 0.28);
            this.triggerFlash('#38bdf8', 0.32);
            this.spawnRing(p.x, p.y, '#38bdf8', 74);
            this.spawnSparkBurst(p.x, p.y, 18, '#67e8f9');
            this.addFloatingText('PERISAI TANGKIS LASER!', p.x, p.y - 38, '#38bdf8', 1.2);
            this.emitHud();
          } else {
            this.spawnComicBombExplosion(p.x, p.y);
            if (p.isHuman) {
              this.triggerShake(18, 0.45);
              this.triggerFlash('#fb7185', 0.42);
            } else {
              this.triggerShake(5, 0.16);
            }
            this.addFloatingText('ZAP!', p.x, p.y - 34, '#fb7185', p.isHuman ? 1.35 : 0.95);
            this.eliminatePlayer(p, `Terkena laser di ${zoneName}`);
          }
        } else if (p.isHuman) {
          this.probabilitiesBeaten++;
          this.spawnSparkBurst(p.x, p.y, 14, '#34d399');
          this.addFloatingText('SELAMAT!', p.x, p.y - 34, '#34d399', 1.2);
        }
      }
    }
  }

  // ============================================================
  // ROUND 3 WORLD: GACHA MACHINES, CROWNS & SMOKE BOMBS
  // ============================================================

  private updateRound3World(dt: number): void {
    // Update machines
    for (const m of this.machines) {
      if (m.cooldown > 0) m.cooldown = Math.max(0, m.cooldown - dt);
      if (m.bounceAnim > 0) m.bounceAnim = Math.max(0, m.bounceAnim - dt * 3.5);
      if (m.flashTimer > 0) m.flashTimer = Math.max(0, m.flashTimer - dt * 2.5);

      if (this.subPhase === 'active' && m.cooldown <= 0) {
        // Find closest alive, non-stunned player standing on the glowing pad
        let triggerer: PlayerEntity | null = null;
        let bestDist = Infinity;
        for (const p of this.players) {
          if (!p.alive || p.stunTimer > 0) continue;
          const dist = Math.hypot(p.x - m.x, p.y - m.padY);
          if (dist <= m.padRadius && dist < bestDist) {
            bestDist = dist;
            triggerer = p;
          }
        }

        if (triggerer) {
          this.triggerGachaMachine(m, triggerer);
        }
      }
    }

    // Update physical Gacha Drops (Crowns & Smoke Bombs)
    for (let i = this.drops.length - 1; i >= 0; i--) {
      const d = this.drops[i];
      if (d.done) {
        this.drops.splice(i, 1);
        continue;
      }

      d.age += dt;
      // Arc & bounce physics
      d.x += d.vx * dt;
      d.y += d.vy * dt;
      d.vx *= Math.pow(0.08, dt);
      d.vy *= Math.pow(0.08, dt);

      if (d.z > 0 || d.vz !== 0) {
        d.z += d.vz * dt;
        d.vz -= GRAVITY * 0.9 * dt;
        if (d.z <= 0) {
          d.z = 0;
          if (Math.abs(d.vz) > 95) {
            d.vz = -d.vz * 0.35;
          } else {
            d.vz = 0;
          }
        }
      }

      // Clamp drop inside Round 3 arena
      d.x = Math.max(R3_ARENA_LEFT + 30, Math.min(R3_ARENA_RIGHT - 30, d.x));
      d.y = Math.max(R3_ARENA_TOP + 120, Math.min(R3_ARENA_BOTTOM - 30, d.y));

      if (d.type === 'crown') {
        // Gentle magnetic pull toward triggerer after 0.2s so triggering feels super responsive
        if (d.age > 0.22 && d.z < 28) {
          const pref = this.players.find((p) => p.id === d.preferredPlayerId && p.alive && p.stunTimer <= 0);
          if (pref) {
            const dx = pref.x - d.x;
            const dy = pref.y - d.y;
            const dist = Math.hypot(dx, dy);
            if (dist < 115 && dist > 1) {
              d.x += (dx / dist) * 260 * dt;
              d.y += (dy / dist) * 260 * dt;
            }
          }
        }

        // Check pickup by any alive non-stunned player
        if (d.age > 0.16) {
          for (const p of this.players) {
            if (!p.alive || p.stunTimer > 0) continue;
            const dist = Math.hypot(p.x - d.x, p.y - d.y);
            if (dist < p.radius + 20 && d.z < 42) {
              d.done = true;
              p.crowns += 1;
              arcadeAudio.crownCollect(p.isHuman);
              this.spawnSparkBurst(d.x, d.y, p.isHuman ? 14 : 6, '#facc15');
              if (p.isHuman) {
                this.probabilitiesBeaten++;
                this.addFloatingText('+1 MAHKOTA!', p.x, p.y - 34, '#facc15', 1.15);
              }
              this.emitHud();
              break;
            }
          }
        }

        if (d.age > 9) d.done = true;
      } else {
        // Smoke bomb fuse countdown
        d.fuseTimer -= dt;
        if (d.fuseTimer <= 0) {
          d.done = true;
          this.explodeSmokeBomb(d);
        }
      }
    }
  }

  private triggerGachaMachine(m: GachaMachineData, triggerer: PlayerEntity): void {
    m.cooldown = m.maxCooldown;
    m.bounceAnim = 1.0;

    if (triggerer.isHuman) {
      triggerer.spins[m.id]++;
      this.playerMachineTriggers[m.id] = (this.playerMachineTriggers[m.id] || 0) + 1;
      arcadeAudio.gachaSpin();
    }

    // Authentic experimental probability roll from machine's hidden true probability!
    const isCrown = Math.random() < m.trueCrownProb;
    const result = isCrown ? 'crown' : 'bomb';
    m.history.push(result);
    m.flashColor = isCrown ? '#facc15' : '#a855f7';
    m.flashTimer = 1.0;

    // Launch physical capsule outward toward the pad / front arena
    const angle = Math.PI * 0.5 + (Math.random() - 0.5) * 1.15;
    const speed = isCrown ? 160 + Math.random() * 90 : 120 + Math.random() * 85;
    this.drops.push({
      id: this.nextDropId++,
      type: result,
      machineId: m.id,
      x: m.x,
      y: m.y + 42,
      z: 52,
      vx: Math.cos(angle) * speed,
      vy: Math.sin(angle) * speed + 70,
      vz: 245,
      fuseTimer: 0.72,
      maxFuse: 0.72,
      age: 0,
      done: false,
      preferredPlayerId: triggerer.id,
    });
  }

  private explodeSmokeBomb(drop: GachaDrop): void {
    const blastRadius = 78;
    arcadeAudio.smokePoof();
    this.spawnRing(drop.x, drop.y, '#c084fc', blastRadius);

    // Cartoon purple-white smoke clouds + dizzy stars
    for (let i = 0; i < 12; i++) {
      const ang = Math.random() * Math.PI * 2;
      const spd = 40 + Math.random() * 115;
      this.particles.push({
        kind: 'smoke',
        x: drop.x,
        y: drop.y,
        z: 8,
        vx: Math.cos(ang) * spd,
        vy: Math.sin(ang) * spd,
        vz: 45 + Math.random() * 75,
        size: 16 + Math.random() * 18,
        color: i % 3 === 0 ? '#d8b4fe' : '#f1f5f9',
        alpha: 0.9,
        life: 0.65 + Math.random() * 0.25,
        maxLife: 0.9,
        rotation: Math.random() * Math.PI * 2,
        vRot: (Math.random() - 0.5) * 4,
      });
    }

    for (const p of this.players) {
      if (!p.alive) continue;
      const dx = p.x - drop.x;
      const dy = p.y - drop.y;
      const dist = Math.hypot(dx, dy);
      if (dist < blastRadius && p.z < 36) {
        if (p.shieldActive) {
          p.shieldActive = false;
          p.shieldTimer = 0;
          this.shieldSaved = true;
          arcadeAudio.shieldBlock();
          this.spawnRing(p.x, p.y, '#38bdf8', 68);
          this.addFloatingText('PERISAI ELAK BOM!', p.x, p.y - 36, '#38bdf8', 1.15);
          this.emitHud();
        } else {
          const nx = dx / (dist || 1);
          const ny = dy / (dist || 1);
          p.vx = nx * 360;
          p.vy = ny * 360;
          p.vz = 220;
          p.stunTimer = 0.92;
          p.smokeHits += 1;
          if (p.isHuman) {
            this.triggerShake(12, 0.3);
            this.triggerFlash('#a855f7', 0.28);
            this.addFloatingText('PENING!', p.x, p.y - 34, '#e879f9', 1.15);
          }
        }
      }
    }
  }

  // ============================================================
  // ROUND RESOLVING & ANALISIS PANTAS TRANSITIONS
  // ============================================================

  private beginRoundResolving(): void {
    this.subPhase = 'resolving';

    if (this.round === 1) {
      this.subPhaseTimer = 1.6;
      // Shatter bridges & eliminate any player who didn't finish in time
      for (const b of this.bridges) {
        for (const t of b.tiles) {
          t.state = 'shattered';
        }
      }
      for (const p of this.players) {
        if (p.alive && !p.finishedRound1) {
          this.spawnComicBombExplosion(p.x, p.y);
          this.eliminatePlayer(p, 'Masa tamat sebelum tiba di garisan penamat');
        }
      }
      this.introBanner = 'MASA TAMAT!';
      this.emitHud();
      return;
    }

    if (this.round === 2) {
      this.subPhaseTimer = 2.6;
      this.startRound2Resolving();
      this.emitHud();
      return;
    }

    if (this.round === 3) {
      this.subPhaseTimer = 1.8;
      const ranked = this.getRound3Ranking();
      const winner = ranked[0];
      const human = this.getHuman();
      if (human && winner && winner.id === human.id) {
        this.introBanner = 'JUARA ROYALE!';
        arcadeAudio.victoryFanfare();
        this.spawnConfettiBurst(human.x, human.y, 65);
      } else {
        this.introBanner = 'MASA TAMAT!';
        arcadeAudio.finishPlatform();
        if (winner) this.spawnConfettiBurst(winner.x, winner.y, 40);
      }
      this.emitHud();
    }
  }

  private completeRoundResolving(): void {
    const human = this.players.find(p => p.isHuman && p.alive);
    if (!human) {
      // Once the last person's result has been saved, only the bots remain.
      if (!this.finalStats) this.enterEliminationGameOver();
      else if (!this.getAliveCount() || this.round === 3) this.screen = 'gameover';
      else if (this.round === 1) this.initRound2();
      else this.initRound3();
      return;
    }

    if (this.round === 1) {
      this.roundsCleared = 1;
      this.totalDecisions++;
      const bestIdx = getBestBridgeIndex(this.bridges);
      if (human.chosenBridge === bestIdx) {
        this.optimalDecisions++;
      }
      this.currentAnalisis = buildRound1Analisis(
        this.bridges,
        human.chosenBridge,
        this.getAliveCount(),
        TOTAL_PLAYERS
      );
      this.pendingGameOverAfterAnalisis = false;
      this.enterAnalisisScreen();
      return;
    }

    if (this.round === 2) {
      this.roundsCleared = 2;
      this.totalDecisions++;
      const safestIdx = getSafestZoneIndex(this.zones);
      if (human.chosenZone === safestIdx) {
        this.optimalDecisions++;
      }
      this.currentAnalisis = buildRound2Analisis(
        this.zones,
        human.chosenZone,
        this.getAliveCount(),
        TOTAL_PLAYERS
      );
      this.pendingGameOverAfterAnalisis = false;
      this.enterAnalisisScreen();
      return;
    }

    if (this.round === 3) {
      this.roundsCleared = 3;
      this.totalDecisions++;

      // Find player's favorite machine (most triggered)
      let favIdx = -1;
      let maxTrigs = 0;
      for (let i = 0; i < 3; i++) {
        if (this.playerMachineTriggers[i] > maxTrigs) {
          maxTrigs = this.playerMachineTriggers[i];
          favIdx = i;
        }
      }

      let bestTrueIdx = 0;
      for (let i = 1; i < this.machines.length; i++) {
        if (this.machines[i].trueCrownProb > this.machines[bestTrueIdx].trueCrownProb) {
          bestTrueIdx = i;
        }
      }
      if (favIdx === bestTrueIdx) {
        this.optimalDecisions++;
      }

      const ranked = this.getRound3Ranking();
      const humanRank = ranked.findIndex((p) => p.isHuman) + 1;
      const isChamp = humanRank === 1;

      this.currentAnalisis = buildRound3Analisis(
        this.machines,
        favIdx,
        this.getAliveCount(),
        TOTAL_PLAYERS
      );

      this.finalStats = {
        placement: humanRank > 0 ? humanRank : this.getAliveCount(),
        totalPlayers: TOTAL_PLAYERS,
        isChampion: isChamp,
        roundsCleared: 3,
        optimalDecisions: this.optimalDecisions,
        totalDecisions: this.totalDecisions,
        probabilitiesBeaten: this.probabilitiesBeaten,
        shieldSaved: this.shieldSaved,
        crownsCollected: human.crowns,
        eliminationReason: isChamp
          ? 'Anda menguasai semua pusingan & menjuarai Mesin Gacha Royale!'
          : `Tamat di tempat #${humanRank} dengan ${human.crowns} Mahkota.`,
        lastAnalisis: this.currentAnalisis,
      };

      this.pendingGameOverAfterAnalisis = true;
      this.enterAnalisisScreen();
    }
  }

  private enterAnalisisScreen(): void {
    this.screen = 'analisis';
    this.analisisTimer = ANALISIS_DURATION;
    this.emitHud();
  }

  private finishAnalisisTransition(): void {
    if (this.pendingGameOverAfterAnalisis) {
      this.screen = 'gameover';
      this.emitHud();
      return;
    }

    this.screen = 'playing';
    if (this.round === 1) {
      this.initRound2();
    } else if (this.round === 2) {
      this.initRound3();
    }
    this.emitHud();
  }

  private eliminatePlayer(p: PlayerEntity, reason: string): void {
    if (!p.alive) return;
    p.alive = false;
    this.eliminatedOrderCount++;
    p.eliminationRank = Math.max(1, TOTAL_PLAYERS - this.eliminatedOrderCount + 1);
    p.eliminationReason = reason;
    p.eliminatedAt = this.worldTime;
    p.knockoutAnim = 1.25;
    p.vz = 470;
    p.vx = (Math.random() - 0.5) * 320;
    p.vy = 160 + Math.random() * 120;

    if (p.isHuman && !this.players.some(other => other.isHuman && other.alive)) {
      arcadeAudio.eliminationSound();
      this.humanEliminationDelay = 1.35;
    }
    this.emitHud();
  }

  private enterEliminationGameOver(): void {
    const human = this.getHuman();
    if (!human) return;

    let roundAnalisis: AnalisisData | null = null;
    if (this.round === 1 && this.bridges.length > 0) {
      this.totalDecisions++;
      const bestIdx = getBestBridgeIndex(this.bridges);
      if (human.chosenBridge === bestIdx) this.optimalDecisions++;
      roundAnalisis = buildRound1Analisis(
        this.bridges,
        human.chosenBridge,
        this.getAliveCount(),
        TOTAL_PLAYERS
      );
    } else if (this.round === 2 && this.zones.length > 0) {
      this.totalDecisions++;
      const safestIdx = getSafestZoneIndex(this.zones);
      if (human.chosenZone === safestIdx) this.optimalDecisions++;
      roundAnalisis = buildRound2Analisis(
        this.zones,
        human.chosenZone,
        this.getAliveCount(),
        TOTAL_PLAYERS
      );
    }

    this.finalStats = {
      placement: human.eliminationRank || Math.max(2, this.getAliveCount() + 1),
      totalPlayers: TOTAL_PLAYERS,
      isChampion: false,
      roundsCleared: this.roundsCleared,
      optimalDecisions: this.optimalDecisions,
      totalDecisions: Math.max(1, this.totalDecisions),
      probabilitiesBeaten: this.probabilitiesBeaten,
      shieldSaved: this.shieldSaved,
      crownsCollected: human.crowns,
      eliminationReason: human.eliminationReason || 'Tersingkir di arena!',
      lastAnalisis: roundAnalisis,
    };

    this.screen = 'gameover';
    this.emitHud();
  }

  // Resolve the remaining AI rounds without playing a minute of sounds or
  // making eliminated players wait. Keep their original ranks and reviews.
  public finishBotRounds(): void {
    if (this.screen !== 'gameover' || this.round === 3 || !this.getAliveCount() ||
        !this.finalStats || this.players.some(p => p.isHuman && p.alive)) return;
    const muted = arcadeAudio.isMuted();
    try {
      arcadeAudio.setMuted(true);
      this.humanEliminationDelay = -1;
      this.screen = 'playing';
      while (this.screen === 'playing') this.update(0.025);
    } finally {
      arcadeAudio.setMuted(muted);
    }
  }

  public getFinalRanking(): PlayerEntity[] {
    return [
      ...this.getRound3Ranking(),
      ...this.players.filter(p => !p.alive).sort((a, b) => a.eliminationRank - b.eliminationRank),
    ];
  }

  public getRound3Ranking(): PlayerEntity[] {
    return this.players
      .filter((p) => p.alive)
      .sort((a, b) => {
        if (b.crowns !== a.crowns) return b.crowns - a.crowns;
        if (a.smokeHits !== b.smokeHits) return a.smokeHits - b.smokeHits;
        return Number(b.isHuman) - Number(a.isHuman);
      });
  }

  // ============================================================
  // CAMERA, FX & PARTICLES
  // ============================================================

  private updateCamera(dt: number): void {
    const human = this.getHuman();
    let targetX = ARENA_WIDTH / 2;
    let targetY = ARENA_HEIGHT / 2;

    if (human && (human.alive || human.knockoutAnim > 0)) {
      if (this.round === 1) {
        // Keep all 3 holographic signs & full bridge gloriously visible while gently tracking player!
        targetX = ARENA_WIDTH / 2 + (human.x - ARENA_WIDTH / 2) * 0.26;
        targetY = 440 + (human.y - 440) * 0.16;
      } else if (this.round === 2) {
        targetX = ARENA_WIDTH / 2 + (human.x - ARENA_WIDTH / 2) * 0.18;
        targetY = 445 + (human.y - 445) * 0.16;
      } else {
        targetX = ARENA_WIDTH / 2 + (human.x - ARENA_WIDTH / 2) * 0.2;
        targetY = 450 + (human.y - 450) * 0.16;
      }
    }

    const smooth = 1 - Math.exp(-6.5 * dt);
    this.camX += (targetX - this.camX) * smooth;
    this.camY += (targetY - this.camY) * smooth;
  }

  public triggerShake(intensity: number, duration: number): void {
    this.shakeIntensity = Math.max(this.shakeIntensity, intensity);
    this.shakeTime = Math.max(this.shakeTime, duration);
  }

  public triggerFlash(color: string, alpha: number): void {
    this.flashColor = color;
    this.flashAlpha = Math.max(this.flashAlpha, alpha);
  }

  private spawnComicBombExplosion(x: number, y: number): void {
    this.spawnRing(x, y, '#facc15', 70);

    // Big fluffy white cartoon smoke puffs
    for (let i = 0; i < 10; i++) {
      const ang = (i / 10) * Math.PI * 2 + Math.random() * 0.4;
      const spd = 45 + Math.random() * 110;
      this.particles.push({
        kind: 'smoke',
        x,
        y,
        z: 10,
        vx: Math.cos(ang) * spd,
        vy: Math.sin(ang) * spd,
        vz: 55 + Math.random() * 90,
        size: 16 + Math.random() * 18,
        color: i % 3 === 0 ? '#fef3c7' : '#ffffff',
        alpha: 0.95,
        life: 0.65 + Math.random() * 0.3,
        maxLife: 0.95,
        rotation: Math.random() * Math.PI * 2,
        vRot: (Math.random() - 0.5) * 3,
      });
    }

    // Golden comic stars!
    for (let i = 0; i < 8; i++) {
      const ang = Math.random() * Math.PI * 2;
      const spd = 110 + Math.random() * 165;
      this.particles.push({
        kind: 'star',
        x,
        y,
        z: 16,
        vx: Math.cos(ang) * spd,
        vy: Math.sin(ang) * spd,
        vz: 140 + Math.random() * 140,
        size: 10 + Math.random() * 8,
        color: i % 2 === 0 ? '#facc15' : '#fb923c',
        alpha: 1,
        life: 0.75 + Math.random() * 0.25,
        maxLife: 1.0,
        rotation: Math.random() * Math.PI * 2,
        vRot: (Math.random() - 0.5) * 10,
      });
    }
  }

  private spawnSparkBurst(x: number, y: number, count: number, color: string): void {
    for (let i = 0; i < count; i++) {
      const ang = Math.random() * Math.PI * 2;
      const spd = 70 + Math.random() * 160;
      this.particles.push({
        kind: 'spark',
        x,
        y,
        z: 12,
        vx: Math.cos(ang) * spd,
        vy: Math.sin(ang) * spd,
        vz: 70 + Math.random() * 120,
        size: 4 + Math.random() * 4,
        color,
        alpha: 1,
        life: 0.4 + Math.random() * 0.25,
        maxLife: 0.65,
        rotation: 0,
        vRot: 0,
      });
    }
  }

  private spawnDustPuff(x: number, y: number, count: number): void {
    for (let i = 0; i < count; i++) {
      const ang = Math.random() * Math.PI * 2;
      this.particles.push({
        kind: 'smoke',
        x,
        y,
        z: 2,
        vx: Math.cos(ang) * 45,
        vy: Math.sin(ang) * 45,
        vz: 20,
        size: 7 + Math.random() * 6,
        color: '#e0f2fe',
        alpha: 0.65,
        life: 0.32,
        maxLife: 0.32,
        rotation: 0,
        vRot: 0,
      });
    }
  }

  private spawnRing(x: number, y: number, color: string, maxRadius: number): void {
    this.particles.push({
      kind: 'ring',
      x,
      y,
      z: 2,
      vx: 0,
      vy: 0,
      vz: 0,
      size: maxRadius,
      color,
      alpha: 0.9,
      life: 0.38,
      maxLife: 0.38,
      rotation: 0,
      vRot: 0,
    });
  }

  private spawnConfettiBurst(x: number, y: number, count: number): void {
    const colors = ['#facc15', '#22d3ee', '#f472b6', '#34d399', '#a78bfa', '#fb923c'];
    for (let i = 0; i < count; i++) {
      const ang = Math.random() * Math.PI * 2;
      const spd = 65 + Math.random() * 210;
      this.particles.push({
        kind: 'confetti',
        x,
        y,
        z: 28,
        vx: Math.cos(ang) * spd,
        vy: Math.sin(ang) * spd,
        vz: 160 + Math.random() * 220,
        size: 6 + Math.random() * 6,
        color: colors[i % colors.length],
        alpha: 1,
        life: 1.5 + Math.random() * 0.9,
        maxLife: 2.4,
        rotation: Math.random() * Math.PI * 2,
        vRot: (Math.random() - 0.5) * 10,
      });
    }
  }

  private spawnAmbientConfetti(dt: number, rate: number): void {
    if (Math.random() > dt * 14 * rate) return;
    const colors = ['#facc15', '#22d3ee', '#f472b6', '#34d399', '#c084fc'];
    this.particles.push({
      kind: 'confetti',
      x: 90 + Math.random() * (ARENA_WIDTH - 180),
      y: 70 + Math.random() * 140,
      z: 180 + Math.random() * 80,
      vx: (Math.random() - 0.5) * 35,
      vy: 28 + Math.random() * 35,
      vz: -38 - Math.random() * 28,
      size: 5 + Math.random() * 5,
      color: colors[Math.floor(Math.random() * colors.length)],
      alpha: 0.85,
      life: 2.8,
      maxLife: 2.8,
      rotation: Math.random() * Math.PI * 2,
      vRot: (Math.random() - 0.5) * 6,
    });
  }

  private addFloatingText(
    text: string,
    x: number,
    y: number,
    color: string,
    scale = 1.0
  ): void {
    this.floatingTexts.push({
      text,
      x,
      y,
      z: 24,
      color,
      strokeColor: '#120636',
      scale,
      life: 1.05,
      maxLife: 1.05,
    });
  }

  private updateParticles(dt: number): void {
    for (let i = this.particles.length - 1; i >= 0; i--) {
      const pt = this.particles[i];
      pt.life -= dt;
      if (pt.life <= 0) {
        this.particles.splice(i, 1);
        continue;
      }
      pt.x += pt.vx * dt;
      pt.y += pt.vy * dt;
      pt.z = Math.max(0, pt.z + pt.vz * dt);
      pt.rotation += pt.vRot * dt;

      if (pt.kind === 'star' || pt.kind === 'spark') {
        pt.vz -= GRAVITY * 0.5 * dt;
      } else if (pt.kind === 'smoke') {
        pt.vx *= Math.pow(0.25, dt);
        pt.vy *= Math.pow(0.25, dt);
        pt.size += dt * 14;
      } else if (pt.kind === 'confetti') {
        pt.vx += Math.sin(this.worldTime * 6 + pt.rotation) * 18 * dt;
        if (pt.vz > -55) pt.vz -= 220 * dt;
      }
    }
    if (this.particles.length > 360) {
      this.particles.splice(0, this.particles.length - 360);
    }
  }

  private updateFloatingTexts(dt: number): void {
    for (let i = this.floatingTexts.length - 1; i >= 0; i--) {
      const ft = this.floatingTexts[i];
      ft.life -= dt;
      ft.z += dt * 44;
      if (ft.life <= 0) {
        this.floatingTexts.splice(i, 1);
      }
    }
  }

  // ============================================================
  // HUD SNAPSHOT EMISSION
  // ============================================================

  private emitHudThrottled(dt: number): void {
    this.hudEmitAccum += dt;
    if (this.hudEmitAccum >= 0.06) {
      this.hudEmitAccum = 0;
      this.emitHud();
    }
  }

  public emitHud(): void {
    const human = this.getHuman();
    const meta = ROUND_TITLES[this.round];

    let leaderboard: LeaderboardEntry[] = [];
    if (this.round === 3) {
      leaderboard = this.getRound3Ranking()
        .slice(0, 4)
        .map((p) => ({
          id: p.id,
          name: p.name,
          crowns: p.crowns,
          isHuman: p.isHuman,
          color: p.palette.hoodie,
        }));
    }

    this.hudCallback({
      screen: this.screen,
      round: this.round,
      roundTitle: meta.title,
      roundSubTitle: meta.subtitle,
      subPhase: this.subPhase,
      introBanner: this.introBanner,
      timerSeconds: this.timer,
      aliveCount: this.getAliveCount(),
      totalPlayers: TOTAL_PLAYERS,
      dashCooldownRatio: human ? human.dashCooldown / PLAYER_DASH_COOLDOWN : 0,
      shieldCharges: human ? human.shieldCharges : 0,
      shieldActive: human ? human.shieldActive : false,
      shieldTimer: human ? human.shieldTimer : 0,
      playerAlive: human ? human.alive : false,
      playerCrowns: human ? human.crowns : 0,
      leaderboard,
      analisis: this.currentAnalisis,
      analisisTimeLeft: Math.max(0, this.analisisTimer),
      stats: this.finalStats,
      muted: arcadeAudio.isMuted(),
    });
  }
}
