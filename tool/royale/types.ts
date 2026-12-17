export type GameScreen = 'menu' | 'playing' | 'analisis' | 'gameover';
export type RoundNumber = 1 | 2 | 3;
export type RoundSubPhase = 'intro' | 'active' | 'resolving';
export type HeadwearType = 'cap' | 'beanie' | 'headphones' | 'visor' | 'cat' | 'bunny' | 'bear' | 'dino';

export interface AvatarPalette {
  id: string;
  name: string;
  hoodie: string;
  hoodieDark: string;
  accent: string;
  backpack: string;
  headwear: HeadwearType;
  headwearColor: string;
  skin: string;
}

export interface InputState {
  moveX: number;
  moveY: number;
  dashPressed: boolean;
  jumpPressed: boolean;
  shieldPressed: boolean;
}

export type AIPersonality = 'smart' | 'trapped' | 'random';

export interface PlayerEntity {
  id: string;
  name: string;
  isHuman: boolean;
  palette: AvatarPalette;

  x: number;
  y: number;
  z: number;
  vx: number;
  vy: number;
  vz: number;
  radius: number;

  facingX: number;
  facingY: number;
  stridePhase: number;
  squish: number;

  alive: boolean;
  eliminatedAt: number;
  eliminationRank: number;
  eliminationReason: string;
  finishedRound1: boolean;

  dashCooldown: number;
  dashTimer: number;
  dashDirX: number;
  dashDirY: number;

  shieldCharges: number;
  shieldActive: boolean;
  shieldTimer: number;

  stunTimer: number;
  knockoutAnim: number; // >0 means flying out comically
  spinAngle: number;

  // Round-specific tracking
  currentBridge: number;
  lastCheckedRow: number;
  chosenBridge: number;
  chosenZone: number;
  laserTargeted: boolean;
  laserHitTime: number;
  laserHitResolved: boolean;

  crowns: number;
  smokeHits: number;
  spins: number[];

  // AI fields
  aiType: AIPersonality;
  aiTargetX: number;
  aiTargetY: number;
  aiDecisionTimer: number;
  aiChosenBridge: number;
  aiChosenZone: number;
  aiTargetMachine: number;
  aiReactionOffset: number;
}

export interface BridgeTile {
  col: number;
  row: number;
  state: 'idle' | 'safe' | 'bomb' | 'shattered';
  flashTimer: number;
}

export interface BridgeData {
  id: number;
  label: string;
  safeCount: number;
  bombCount: number;
  totalCount: number;
  safeProb: number;
  x: number; // left edge
  width: number;
  topY: number; // finish side
  bottomY: number; // start side
  rowsCount: number;
  tiles: BridgeTile[];
}

export interface LaserBeam {
  x1: number;
  y1: number;
  x2: number;
  y2: number;
  color: string;
  width: number;
  life: number;
  maxLife: number;
  targetPlayerId?: string;
}

export interface LaserZoneData {
  id: number;
  name: string;
  shortName: string;
  colorHex: string;
  glowHex: string;
  fillHex: string;
  x: number;
  y: number;
  width: number;
  height: number;
  laserNum: number;
  laserDen: number;
  laserProb: number;
  safeProb: number;
  hitFlash: number;
}

export type GachaResult = 'crown' | 'bomb';

export interface GachaMachineData {
  id: number;
  label: string;
  accentColor: string;
  glowColor: string;
  x: number;
  y: number;
  padY: number;
  padRadius: number;
  trueCrownProb: number;
  history: GachaResult[]; // full spin history (pre-seeded 10 + live)
  cooldown: number;
  maxCooldown: number;
  bounceAnim: number;
  flashColor: string;
  flashTimer: number;
}

export interface GachaDrop {
  id: number;
  type: GachaResult;
  machineId: number;
  x: number;
  y: number;
  z: number;
  vx: number;
  vy: number;
  vz: number;
  fuseTimer: number;
  maxFuse: number;
  age: number;
  done: boolean;
  preferredPlayerId: string;
}

export type ParticleKind = 'smoke' | 'star' | 'spark' | 'shard' | 'ring' | 'confetti' | 'trail';

export interface Particle {
  kind: ParticleKind;
  x: number;
  y: number;
  z: number;
  vx: number;
  vy: number;
  vz: number;
  size: number;
  color: string;
  alpha: number;
  life: number;
  maxLife: number;
  rotation: number;
  vRot: number;
}

export interface FloatingText {
  text: string;
  x: number;
  y: number;
  z: number;
  color: string;
  strokeColor: string;
  scale: number;
  life: number;
  maxLife: number;
}

export interface AnalisisBarItem {
  label: string;
  formula: string;
  percent: number;
  isBest: boolean;
  isPlayerChoice: boolean;
  accentColor: string;
  extraNote?: string;
}

export interface AnalisisData {
  round: RoundNumber;
  topicBadge: string;
  title: string;
  headline: string;
  takeaway: string;
  playerDidOptimal: boolean;
  playerChoiceLabel: string;
  items: AnalisisBarItem[];
  survivedCount: number;
  totalPlayers: number;
  nextRoundLabel: string | null;
}

export interface MatchStats {
  placement: number;
  totalPlayers: number;
  isChampion: boolean;
  roundsCleared: number;
  optimalDecisions: number;
  totalDecisions: number;
  probabilitiesBeaten: number;
  shieldSaved: boolean;
  crownsCollected: number;
  eliminationReason: string;
  lastAnalisis: AnalisisData | null;
}

export interface LeaderboardEntry {
  id: string;
  name: string;
  crowns: number;
  isHuman: boolean;
  color: string;
}

export interface HudSnapshot {
  screen: GameScreen;
  round: RoundNumber;
  roundTitle: string;
  roundSubTitle: string;
  subPhase: RoundSubPhase;
  introBanner: string;
  timerSeconds: number;
  aliveCount: number;
  totalPlayers: number;
  dashCooldownRatio: number; // 0 = ready, 1 = full cooldown
  shieldCharges: number;
  shieldActive: boolean;
  shieldTimer: number;
  playerAlive: boolean;
  playerCrowns: number;
  leaderboard: LeaderboardEntry[];
  analisis: AnalisisData | null;
  analisisTimeLeft: number;
  stats: MatchStats | null;
  muted: boolean;
}
