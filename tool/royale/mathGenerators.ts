import {
  ARENA_WIDTH,
  R1_BRIDGE_BOTTOM_Y,
  R1_BRIDGE_GAP,
  R1_BRIDGE_TOP_Y,
  R1_BRIDGE_WIDTH,
  R1_ROWS_COUNT,
  R2_ARENA_BOTTOM,
  R2_ARENA_LEFT,
  R2_ARENA_RIGHT,
  R2_ARENA_TOP,
  R2_DIVIDER_HALF,
  R3_ARENA_LEFT,
  R3_ARENA_RIGHT,
  R3_ARENA_TOP,
} from './constants';
import {
  AnalisisBarItem,
  AnalisisData,
  BridgeData,
  BridgeTile,
  GachaMachineData,
  GachaResult,
  LaserZoneData,
} from './types';

function shuffle<T>(arr: T[]): T[] {
  const copy = [...arr];
  for (let i = copy.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}

export function formatPercent(prob: number): string {
  const pct = prob * 100;
  return Number.isInteger(Math.round(pct * 10) / 10)
    ? `${pct.toFixed(0)}%`
    : `${pct.toFixed(1)}%`;
}

// ============================================================
// ROUND 1: JAMBATAN BOM (Kebarangkalian Teori)
// ============================================================

interface BridgePreset {
  best: [number, number]; // [safe, bomb] - highest prob, LOWER raw safe than trap
  trap: [number, number]; // [safe, bomb] - HIGHEST raw safe, lower prob than best
  risky: [number, number]; // [safe, bomb] - lowest prob
}

const ROUND1_PRESETS: BridgePreset[] = [
  { best: [5, 1], trap: [6, 2], risky: [4, 3] }, // 83.3% vs 75.0% vs 57.1%
  { best: [6, 1], trap: [9, 3], risky: [7, 4] }, // 85.7% vs 75.0% vs 63.6%
  { best: [4, 1], trap: [7, 3], risky: [5, 4] }, // 80.0% vs 70.0% vs 55.6%
  { best: [7, 1], trap: [9, 3], risky: [8, 4] }, // 87.5% vs 75.0% vs 66.7%
  { best: [5, 1], trap: [8, 3], risky: [6, 4] }, // 83.3% vs 72.7% vs 60.0%
  { best: [8, 1], trap: [10, 3], risky: [7, 4] }, // 88.9% vs 76.9% vs 63.6%
  { best: [5, 1], trap: [7, 2], risky: [6, 4] }, // 83.3% vs 77.8% vs 60.0%
];

const BRIDGE_LABELS = ['Laluan Kiri', 'Laluan Tengah', 'Laluan Kanan'];

export function generateRound1Bridges(): BridgeData[] {
  const preset = ROUND1_PRESETS[Math.floor(Math.random() * ROUND1_PRESETS.length)];
  const pairs = shuffle([preset.best, preset.trap, preset.risky]);

  const totalSpan = R1_BRIDGE_WIDTH * 3 + R1_BRIDGE_GAP * 2;
  const startX = (ARENA_WIDTH - totalSpan) / 2;

  return pairs.map(([safeCount, bombCount], idx) => {
    const totalCount = safeCount + bombCount;
    const tiles: BridgeTile[] = [];
    for (let row = 0; row < R1_ROWS_COUNT; row++) {
      for (let col = 0; col < 2; col++) {
        tiles.push({
          col,
          row,
          state: 'idle',
          flashTimer: 0,
        });
      }
    }

    return {
      id: idx,
      label: BRIDGE_LABELS[idx],
      safeCount,
      bombCount,
      totalCount,
      safeProb: safeCount / totalCount,
      x: startX + idx * (R1_BRIDGE_WIDTH + R1_BRIDGE_GAP),
      width: R1_BRIDGE_WIDTH,
      topY: R1_BRIDGE_TOP_Y,
      bottomY: R1_BRIDGE_BOTTOM_Y,
      rowsCount: R1_ROWS_COUNT,
      tiles,
    };
  });
}

export function getBestBridgeIndex(bridges: BridgeData[]): number {
  let bestIdx = 0;
  for (let i = 1; i < bridges.length; i++) {
    if (bridges[i].safeProb > bridges[bestIdx].safeProb) {
      bestIdx = i;
    }
  }
  return bestIdx;
}

export function getTrapBridgeIndex(bridges: BridgeData[]): number {
  // Bridge with highest raw safeCount (not necessarily highest probability)
  let trapIdx = 0;
  for (let i = 1; i < bridges.length; i++) {
    if (bridges[i].safeCount > bridges[trapIdx].safeCount) {
      trapIdx = i;
    }
  }
  return trapIdx;
}

export function buildRound1Analisis(
  bridges: BridgeData[],
  playerBridgeIdx: number,
  survivedCount: number,
  totalPlayers: number
): AnalisisData {
  const bestIdx = getBestBridgeIndex(bridges);
  const trapIdx = getTrapBridgeIndex(bridges);
  const best = bridges[bestIdx];
  const trap = bridges[trapIdx];

  const items: AnalisisBarItem[] = bridges.map((b, idx) => ({
    label: b.label,
    formula: `P(Selamat) = ${b.safeCount}/${b.totalCount}`,
    percent: b.safeProb * 100,
    isBest: idx === bestIdx,
    isPlayerChoice: idx === playerBridgeIdx,
    accentColor: idx === bestIdx ? '#22d3ee' : idx === trapIdx ? '#f59e0b' : '#f43f5e',
    extraNote:
      idx === bestIdx
        ? 'Paling Selamat!'
        : idx === trapIdx && trapIdx !== bestIdx
          ? `Perangkap Nombor Besar (${b.safeCount} Selamat)`
          : `${b.safeCount} Selamat • ${b.bombCount} Bom`,
  }));

  const comparison =
    trapIdx !== bestIdx
      ? ` berbanding ${trap.safeCount}/${trap.totalCount} (${formatPercent(trap.safeProb)})`
      : '';

  return {
    round: 1,
    topicBadge: 'KEBARANGKALIAN TEORI • P(A) = n(A) / n(S)',
    title: 'ANALISIS PANTAS: JAMBATAN BOM',
    headline: `Paling Selamat: ${best.label} — P(Selamat) = ${best.safeCount}/${best.totalCount} (${formatPercent(best.safeProb)})${comparison}`,
    takeaway:
      'Jangan tertipu dengan bilangan jubin "SELAMAT" yang besar — sentiasa bandingkan nisbah Selamat kepada Jumlah Keseluruhan!',
    playerDidOptimal: playerBridgeIdx === bestIdx,
    playerChoiceLabel:
      playerBridgeIdx >= 0 ? bridges[playerBridgeIdx].label : 'Tidak Memilih Laluan',
    items,
    survivedCount,
    totalPlayers,
    nextRoundLabel: 'Pusingan 2: Zon Laser',
  };
}

// ============================================================
// ROUND 2: ZON LASER (Peristiwa Pelengkap)
// ============================================================

const ROUND2_FRACTION_SETS: [number, number][][] = [
  [
    [1, 4],
    [3, 5],
    [5, 8],
    [7, 10],
  ],
  [
    [1, 5],
    [1, 2],
    [2, 3],
    [7, 8],
  ],
  [
    [1, 6],
    [2, 5],
    [5, 8],
    [3, 4],
  ],
  [
    [2, 9],
    [1, 2],
    [3, 5],
    [4, 5],
  ],
  [
    [1, 4],
    [2, 5],
    [2, 3],
    [5, 6],
  ],
  [
    [1, 5],
    [3, 8],
    [3, 5],
    [7, 9],
  ],
];

const ZONE_STYLES = [
  {
    name: 'Zon Biru',
    shortName: 'BIRU',
    colorHex: '#38bdf8',
    glowHex: 'rgba(56, 189, 248, 0.7)',
    fillHex: 'rgba(14, 116, 144, 0.42)',
  },
  {
    name: 'Zon Merah',
    shortName: 'MERAH',
    colorHex: '#fb7185',
    glowHex: 'rgba(251, 113, 133, 0.7)',
    fillHex: 'rgba(159, 18, 57, 0.42)',
  },
  {
    name: 'Zon Kuning',
    shortName: 'KUNING',
    colorHex: '#facc15',
    glowHex: 'rgba(250, 204, 21, 0.72)',
    fillHex: 'rgba(161, 98, 7, 0.42)',
  },
  {
    name: 'Zon Hijau',
    shortName: 'HIJAU',
    colorHex: '#34d399',
    glowHex: 'rgba(52, 211, 153, 0.7)',
    fillHex: 'rgba(6, 95, 70, 0.42)',
  },
];

export function generateRound2Zones(): LaserZoneData[] {
  const chosenSet =
    ROUND2_FRACTION_SETS[Math.floor(Math.random() * ROUND2_FRACTION_SETS.length)];
  const fractions = shuffle(chosenSet);

  const midX = (R2_ARENA_LEFT + R2_ARENA_RIGHT) / 2;
  const midY = (R2_ARENA_TOP + R2_ARENA_BOTTOM) / 2;

  const leftW = midX - R2_DIVIDER_HALF - R2_ARENA_LEFT;
  const rightW = R2_ARENA_RIGHT - (midX + R2_DIVIDER_HALF);
  const topH = midY - R2_DIVIDER_HALF - R2_ARENA_TOP;
  const botH = R2_ARENA_BOTTOM - (midY + R2_DIVIDER_HALF);

  const rects = [
    { x: R2_ARENA_LEFT, y: R2_ARENA_TOP, width: leftW, height: topH }, // Biru (TL)
    { x: midX + R2_DIVIDER_HALF, y: R2_ARENA_TOP, width: rightW, height: topH }, // Merah (TR)
    { x: R2_ARENA_LEFT, y: midY + R2_DIVIDER_HALF, width: leftW, height: botH }, // Kuning (BL)
    { x: midX + R2_DIVIDER_HALF, y: midY + R2_DIVIDER_HALF, width: rightW, height: botH }, // Hijau (BR)
  ];

  return ZONE_STYLES.map((style, idx) => {
    const [laserNum, laserDen] = fractions[idx];
    const laserProb = laserNum / laserDen;
    return {
      id: idx,
      ...style,
      ...rects[idx],
      laserNum,
      laserDen,
      laserProb,
      safeProb: 1 - laserProb,
      hitFlash: 0,
    };
  });
}

export function getSafestZoneIndex(zones: LaserZoneData[]): number {
  let bestIdx = 0;
  for (let i = 1; i < zones.length; i++) {
    if (zones[i].safeProb > zones[bestIdx].safeProb) {
      bestIdx = i;
    }
  }
  return bestIdx;
}

export function buildRound2Analisis(
  zones: LaserZoneData[],
  playerZoneIdx: number,
  survivedCount: number,
  totalPlayers: number
): AnalisisData {
  const bestIdx = getSafestZoneIndex(zones);
  const best = zones[bestIdx];
  const compNum = best.laserDen - best.laserNum;

  const items: AnalisisBarItem[] = zones.map((z, idx) => {
    const safeNum = z.laserDen - z.laserNum;
    return {
      label: z.name,
      formula: `P(Selamat) = 1 − ${z.laserNum}/${z.laserDen} = ${safeNum}/${z.laserDen}`,
      percent: z.safeProb * 100,
      isBest: idx === bestIdx,
      isPlayerChoice: idx === playerZoneIdx,
      accentColor: z.colorHex,
      extraNote:
        idx === bestIdx
          ? `Paling Selamat! (Laser hanya ${z.laserNum}/${z.laserDen})`
          : `Peluang Laser: ${z.laserNum}/${z.laserDen}`,
    };
  });

  return {
    round: 2,
    topicBadge: "PERISTIWA PELENGKAP • P(A') = 1 − P(A)",
    title: 'ANALISIS PANTAS: ZON LASER',
    headline: `Paling Selamat: ${best.name} — P(Selamat) = 1 − ${best.laserNum}/${best.laserDen} = ${compNum}/${best.laserDen} (${formatPercent(best.safeProb)})`,
    takeaway:
      'Kebarangkalian laser paling kecil menghasilkan kebarangkalian peristiwa pelengkap (selamat) paling tinggi!',
    playerDidOptimal: playerZoneIdx === bestIdx,
    playerChoiceLabel: playerZoneIdx >= 0 ? zones[playerZoneIdx].name : 'Di Garisan Tengah',
    items,
    survivedCount,
    totalPlayers,
    nextRoundLabel: 'Pusingan 3: Mesin Gacha Royale',
  };
}

// ============================================================
// ROUND 3: MESIN GACHA ROYALE (Kebarangkalian Eksperimen)
// ============================================================

const GACHA_STYLES = [
  { label: 'MESIN A', accentColor: '#22d3ee', glowColor: 'rgba(34, 211, 238, 0.7)' },
  { label: 'MESIN B', accentColor: '#f472b6', glowColor: 'rgba(244, 114, 182, 0.7)' },
  { label: 'MESIN C', accentColor: '#facc15', glowColor: 'rgba(250, 204, 21, 0.75)' },
];

function generatePreseededSpins(trueProb: number, minCrowns: number, maxCrowns: number): GachaResult[] {
  for (let attempt = 0; attempt < 40; attempt++) {
    const arr: GachaResult[] = [];
    let crowns = 0;
    for (let i = 0; i < 10; i++) {
      const isCrown = Math.random() < trueProb;
      if (isCrown) crowns++;
      arr.push(isCrown ? 'crown' : 'bomb');
    }
    if (crowns >= minCrowns && crowns <= maxCrowns) {
      return arr;
    }
  }
  // Deterministic fallback with shuffled order matching target band
  const target = Math.round((minCrowns + maxCrowns) / 2);
  const arr: GachaResult[] = [];
  for (let i = 0; i < 10; i++) {
    arr.push(i < target ? 'crown' : 'bomb');
  }
  return shuffle(arr);
}

export function generateRound3Machines(): GachaMachineData[] {
  const configs = shuffle([
    { prob: 0.78, minC: 7, maxC: 9 },
    { prob: 0.48, minC: 4, maxC: 5 },
    { prob: 0.22, minC: 1, maxC: 3 },
  ]);

  const spanW = R3_ARENA_RIGHT - R3_ARENA_LEFT;
  const xs = [
    R3_ARENA_LEFT + spanW * 0.21,
    R3_ARENA_LEFT + spanW * 0.5,
    R3_ARENA_LEFT + spanW * 0.79,
  ];
  const machineY = R3_ARENA_TOP + 205;

  return GACHA_STYLES.map((style, idx) => {
    const cfg = configs[idx];
    return {
      id: idx,
      label: style.label,
      accentColor: style.accentColor,
      glowColor: style.glowColor,
      x: xs[idx],
      y: machineY,
      padY: machineY + 104,
      padRadius: 54,
      trueCrownProb: cfg.prob,
      history: generatePreseededSpins(cfg.prob, cfg.minC, cfg.maxC),
      cooldown: 0,
      maxCooldown: 0.85,
      bounceAnim: 0,
      flashColor: style.accentColor,
      flashTimer: 0,
    };
  });
}

export function getMachineExperimentalRate(machine: GachaMachineData): {
  crowns: number;
  total: number;
  rate: number;
} {
  const total = machine.history.length;
  let crowns = 0;
  for (const r of machine.history) {
    if (r === 'crown') crowns++;
  }
  return {
    crowns,
    total,
    rate: total > 0 ? crowns / total : 0,
  };
}

export function buildRound3Analisis(
  machines: GachaMachineData[],
  playerFavoriteMachineIdx: number,
  survivedCount: number,
  totalPlayers: number
): AnalisisData {
  let bestTrueIdx = 0;
  for (let i = 1; i < machines.length; i++) {
    if (machines[i].trueCrownProb > machines[bestTrueIdx].trueCrownProb) {
      bestTrueIdx = i;
    }
  }
  const bestM = machines[bestTrueIdx];
  const bestStats = getMachineExperimentalRate(bestM);

  const items: AnalisisBarItem[] = machines.map((m, idx) => {
    const st = getMachineExperimentalRate(m);
    return {
      label: m.label,
      formula: `Eksperimen: ${st.crowns}/${st.total} (${formatPercent(st.rate)})`,
      percent: st.rate * 100,
      isBest: idx === bestTrueIdx,
      isPlayerChoice: idx === playerFavoriteMachineIdx,
      accentColor: m.accentColor,
      extraNote: `Peluang Sebenar Tersembunyi: ${Math.round(m.trueCrownProb * 100)}% Mahkota`,
    };
  });

  return {
    round: 3,
    topicBadge: 'KEBARANGKALIAN EKSPERIMEN • KEKERAPAN RELATIF',
    title: 'ANALISIS PANTAS: MESIN GACHA ROYALE',
    headline: `Mesin Terbaik: ${bestM.label} — Kekerapan Mahkota ${bestStats.crowns}/${bestStats.total} (${formatPercent(bestStats.rate)}) [Sebenar: ${Math.round(bestM.trueCrownProb * 100)}%]`,
    takeaway:
      'Semakin banyak bilangan cubaan dilakukan, kebarangkalian eksperimen akan semakin menghampiri kebarangkalian teori sebenar!',
    playerDidOptimal: playerFavoriteMachineIdx === bestTrueIdx,
    playerChoiceLabel:
      playerFavoriteMachineIdx >= 0 ? machines[playerFavoriteMachineIdx].label : 'Tiada Putaran',
    items,
    survivedCount,
    totalPlayers,
    nextRoundLabel: 'Keputusan Akhir Royale',
  };
}
