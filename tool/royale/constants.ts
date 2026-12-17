import { AvatarPalette, RoundNumber } from './types';

export const TOTAL_PLAYERS = 20;

// Match Flutter's grapheme limit, including combined emoji and accents.
const segments =
  typeof Intl.Segmenter === 'function' ? new Intl.Segmenter(undefined, { granularity: 'grapheme' }) : null;
export function playerName(raw: string) {
  const clean = raw.replace(/[\u0000-\u001f\u202a-\u202e\u2066-\u2069]/g, '').trim();
  return (segments ? Array.from(segments.segment(clean), (s) => s.segment) : Array.from(clean))
    .slice(0, 10)
    .join('');
}

export const ROUND_TITLES: Record<RoundNumber, { title: string; subtitle: string }> = {
  1: {
    title: 'PUSINGAN 1: JAMBATAN BOM',
    subtitle: 'Kebarangkalian Teori',
  },
  2: {
    title: 'PUSINGAN 2: ZON LASER',
    subtitle: 'Peristiwa Pelengkap',
  },
  3: {
    title: 'PUSINGAN 3: MESIN GACHA ROYALE',
    subtitle: 'Kebarangkalian Eksperimen',
  },
};

export const AVATAR_PALETTES: AvatarPalette[] = [
  {
    id: 'kuning-cyber',
    name: 'Kuning Kilat',
    hoodie: '#facc15',
    hoodieDark: '#ca8a04',
    accent: '#22d3ee',
    backpack: '#0ea5e9',
    headwear: 'cap',
    headwearColor: '#facc15',
    skin: '#f6c79c',
  },
  {
    id: 'sian-neon',
    name: 'Sian Neon',
    hoodie: '#06b6d4',
    hoodieDark: '#0e7490',
    accent: '#fde047',
    backpack: '#ec4899',
    headwear: 'headphones',
    headwearColor: '#38bdf8',
    skin: '#f2be92',
  },
  {
    id: 'merah-jambu',
    name: 'Magenta Pop',
    hoodie: '#ec4899',
    hoodieDark: '#be185d',
    accent: '#67e8f9',
    backpack: '#a855f7',
    headwear: 'beanie',
    headwearColor: '#f472b6',
    skin: '#f8cfb0',
  },
  {
    id: 'ungu-galaksi',
    name: 'Ungu Galaksi',
    hoodie: '#8b5cf6',
    hoodieDark: '#5b21b6',
    accent: '#facc15',
    backpack: '#22d3ee',
    headwear: 'visor',
    headwearColor: '#c084fc',
    skin: '#e7b185',
  },
  {
    id: 'hijau-turbo',
    name: 'Hijau Turbo',
    hoodie: '#10b981',
    hoodieDark: '#047857',
    accent: '#fef08a',
    backpack: '#f97316',
    headwear: 'beanie',
    headwearColor: '#34d399',
    skin: '#f1c197',
  },
  {
    id: 'oren-api',
    name: 'Oren Api',
    hoodie: '#f97316',
    hoodieDark: '#c2410c',
    accent: '#38bdf8',
    backpack: '#facc15',
    headwear: 'cap',
    headwearColor: '#ef4444',
    skin: '#e5aa7c',
  },
  {
    id: 'biru-royale',
    name: 'Biru Royale',
    hoodie: '#3b82f6',
    hoodieDark: '#1d4ed8',
    accent: '#f472b6',
    backpack: '#facc15',
    headwear: 'headphones',
    headwearColor: '#60a5fa',
    skin: '#f4c69e',
  },
  {
    id: 'merah-juara',
    name: 'Merah Juara',
    hoodie: '#ef4444',
    hoodieDark: '#b91c1c',
    accent: '#fde047',
    backpack: '#38bdf8',
    headwear: 'cap',
    headwearColor: '#ffffff',
    skin: '#ebb88e',
  },
  {
    id: 'kucing-malam',
    name: 'Kucing Malam',
    hoodie: '#7465d8',
    hoodieDark: '#39306d',
    accent: '#55f5df',
    backpack: '#e48cfa',
    headwear: 'cat',
    headwearColor: '#343052',
    skin: '#efb48d',
  },
  {
    id: 'arnab-salji',
    name: 'Arnab Salji',
    hoodie: '#f1f9ff',
    hoodieDark: '#84c8f7',
    accent: '#ff87ab',
    backpack: '#ba94ff',
    headwear: 'bunny',
    headwearColor: '#f9fcff',
    skin: '#cc885e',
  },
  {
    id: 'beruang-madu',
    name: 'Beruang Madu',
    hoodie: '#ffa52e',
    hoodieDark: '#d2650f',
    accent: '#ffec95',
    backpack: '#dc5064',
    headwear: 'bear',
    headwearColor: '#c87a3e',
    skin: '#fbd2a7',
  },
  {
    id: 'dino-limau',
    name: 'Dino Limau',
    hoodie: '#a5e635',
    hoodieDark: '#39a531',
    accent: '#ff932d',
    backpack: '#009e89',
    headwear: 'dino',
    headwearColor: '#9ce543',
    skin: '#e9ac79',
  },
];

export const BOT_NAMES: string[] = [
  'Aiman',
  'Nurul',
  'Danish',
  'Aina',
  'Haziq',
  'Siti',
  'Faris',
  'Izzati',
  'Amirul',
  'Batrisyia',
  'Zikri',
  'Qistina',
  'Hakim',
  'Sofia',
  'Nabil',
  'Damia',
  'Syafiq',
  'Aleeya',
  'Rayyan',
];

export const ARENA_WIDTH = 1240;
export const ARENA_HEIGHT = 820;

// Round 1 bridge geometry
export const R1_START_Y = 715;
export const R1_FINISH_Y = 185;
export const R1_BRIDGE_BOTTOM_Y = 638;
export const R1_BRIDGE_TOP_Y = 262;
export const R1_BRIDGE_WIDTH = 224;
export const R1_BRIDGE_GAP = 70;
export const R1_ROWS_COUNT = 3; // 3 dramatic stepping glass tile rows per bridge

// Round 2 laser zone arena bounds
export const R2_ARENA_LEFT = 140;
export const R2_ARENA_RIGHT = 1100;
export const R2_ARENA_TOP = 160;
export const R2_ARENA_BOTTOM = 735;
export const R2_DIVIDER_HALF = 14;

// Round 3 gacha arena bounds
export const R3_ARENA_LEFT = 135;
export const R3_ARENA_RIGHT = 1105;
export const R3_ARENA_TOP = 165;
export const R3_ARENA_BOTTOM = 745;

export const PLAYER_BASE_SPEED = 245;
export const PLAYER_DASH_SPEED = 590;
export const PLAYER_DASH_DURATION = 0.22;
export const PLAYER_DASH_COOLDOWN = 2.4;
export const PLAYER_JUMP_VELOCITY = 370;
export const GRAVITY = 1280;
export const SHIELD_DURATION = 10.0;
export const ANALISIS_DURATION = 5.0;
