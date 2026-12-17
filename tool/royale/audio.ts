class ArcadeAudio {
  private ctx: AudioContext | null = null;
  private muted = false;
  private lastBumpTime = 0;
  private lastTileTime = 0;

  private ensureContext(): AudioContext | null {
    if (this.muted) return null;
    if (typeof window === 'undefined') return null;
    if (!this.ctx) {
      const AudioCtx = window.AudioContext || (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
      if (!AudioCtx) return null;
      this.ctx = new AudioCtx();
    }
    if (this.ctx.state === 'suspended') {
      this.ctx.resume().catch(() => {});
    }
    return this.ctx;
  }

  public unlock(): void {
    this.ensureContext();
  }

  public dispose(): void {
    this.ctx?.close().catch(() => {});
    this.ctx = null;
  }

  public isMuted(): boolean {
    return this.muted;
  }

  public setMuted(value: boolean): void {
    this.muted = value;
  }

  public toggleMute(): boolean {
    this.muted = !this.muted;
    if (!this.muted) {
      this.ensureContext();
      this.uiClick();
    }
    return this.muted;
  }

  private playTone(
    freqStart: number,
    freqEnd: number,
    duration: number,
    type: OscillatorType = 'sine',
    volume = 0.16,
    delay = 0
  ): void {
    const ctx = this.ensureContext();
    if (!ctx) return;

    const now = ctx.currentTime + delay;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = type;
    osc.frequency.setValueAtTime(Math.max(20, freqStart), now);
    if (freqEnd !== freqStart) {
      osc.frequency.exponentialRampToValueAtTime(Math.max(20, freqEnd), now + duration);
    }

    gain.gain.setValueAtTime(0.0001, now);
    gain.gain.linearRampToValueAtTime(volume, now + 0.012);
    gain.gain.exponentialRampToValueAtTime(0.0001, now + duration);

    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(now);
    osc.stop(now + duration + 0.02);
  }

  private playNoise(duration: number, volume = 0.14, filterFreq = 1200, delay = 0): void {
    const ctx = this.ensureContext();
    if (!ctx) return;

    const now = ctx.currentTime + delay;
    const bufferSize = Math.max(1, Math.floor(ctx.sampleRate * duration));
    const buffer = ctx.createBuffer(1, bufferSize, ctx.sampleRate);
    const data = buffer.getChannelData(0);
    for (let i = 0; i < bufferSize; i++) {
      data[i] = Math.random() * 2 - 1;
    }

    const noise = ctx.createBufferSource();
    noise.buffer = buffer;

    const filter = ctx.createBiquadFilter();
    filter.type = 'bandpass';
    filter.frequency.setValueAtTime(filterFreq, now);
    filter.Q.setValueAtTime(1.1, now);

    const gain = ctx.createGain();
    gain.gain.setValueAtTime(volume, now);
    gain.gain.exponentialRampToValueAtTime(0.0001, now + duration);

    noise.connect(filter);
    filter.connect(gain);
    gain.connect(ctx.destination);
    noise.start(now);
    noise.stop(now + duration + 0.02);
  }

  public uiClick(): void {
    this.playTone(580, 860, 0.07, 'triangle', 0.12);
  }

  public countdownBeep(urgent: boolean): void {
    if (urgent) {
      this.playTone(880, 920, 0.12, 'square', 0.11);
      this.playTone(1320, 1280, 0.09, 'triangle', 0.09, 0.06);
    } else {
      this.playTone(540, 520, 0.09, 'triangle', 0.09);
    }
  }

  public roundStart(): void {
    this.playTone(523.25, 523.25, 0.11, 'triangle', 0.14, 0);
    this.playTone(659.25, 659.25, 0.11, 'triangle', 0.14, 0.11);
    this.playTone(783.99, 1046.5, 0.28, 'sawtooth', 0.12, 0.22);
    this.playTone(1046.5, 1046.5, 0.3, 'triangle', 0.12, 0.22);
  }

  public jump(): void {
    this.playTone(240, 620, 0.16, 'sine', 0.14);
    this.playTone(360, 740, 0.12, 'triangle', 0.07, 0.02);
  }

  public dash(): void {
    this.playNoise(0.16, 0.16, 2200);
    this.playTone(760, 290, 0.16, 'sawtooth', 0.09);
    this.playTone(1100, 1560, 0.12, 'sine', 0.08, 0.02);
  }

  public shieldActivate(): void {
    const notes = [523.25, 659.25, 783.99, 1046.5];
    notes.forEach((n, idx) => {
      this.playTone(n, n * 1.03, 0.18, 'triangle', 0.12, idx * 0.045);
    });
  }

  public shieldBlock(): void {
    this.playTone(980, 1760, 0.18, 'triangle', 0.18);
    this.playTone(440, 880, 0.22, 'sine', 0.14, 0.03);
    this.playNoise(0.14, 0.12, 3400);
  }

  public tileSafe(isHuman: boolean): void {
    const now = performance.now();
    if (!isHuman && now - this.lastTileTime < 140) return;
    this.lastTileTime = now;
    const vol = isHuman ? 0.12 : 0.045;
    this.playTone(680, 960, 0.11, 'sine', vol);
    if (isHuman) {
      this.playTone(1020, 1320, 0.1, 'triangle', 0.08, 0.04);
    }
  }

  public bombBounce(isHuman: boolean): void {
    const volScale = isHuman ? 1.0 : 0.5;
    // Cartoon pop + boing + smoke burst
    this.playNoise(0.28, 0.22 * volScale, 420);
    this.playTone(190, 58, 0.28, 'sawtooth', 0.18 * volScale);
    this.playTone(280, 620, 0.18, 'sine', 0.14 * volScale, 0.05);
    this.playTone(620, 260, 0.2, 'triangle', 0.1 * volScale, 0.14);
  }

  public laserCharge(): void {
    this.playTone(180, 740, 0.45, 'sawtooth', 0.09);
    this.playTone(260, 980, 0.45, 'sine', 0.07);
  }

  public laserZap(): void {
    this.playTone(1350, 210, 0.24, 'sawtooth', 0.13);
    this.playNoise(0.2, 0.14, 2600);
  }

  public gachaSpin(): void {
    this.playTone(440, 660, 0.06, 'square', 0.07, 0);
    this.playTone(587, 880, 0.07, 'square', 0.07, 0.055);
  }

  public crownCollect(isHuman: boolean): void {
    const v = isHuman ? 0.15 : 0.05;
    this.playTone(987.77, 1046.5, 0.11, 'triangle', v, 0);
    this.playTone(1318.5, 1567.98, 0.2, 'triangle', v, 0.08);
  }

  public smokePoof(): void {
    this.playNoise(0.24, 0.18, 600);
    this.playTone(340, 140, 0.22, 'triangle', 0.14);
  }

  public bump(): void {
    const now = performance.now();
    if (now - this.lastBumpTime < 120) return;
    this.lastBumpTime = now;
    this.playTone(210, 130, 0.065, 'sine', 0.07);
  }

  public finishPlatform(): void {
    this.playTone(659.25, 659.25, 0.1, 'triangle', 0.14, 0);
    this.playTone(783.99, 783.99, 0.1, 'triangle', 0.14, 0.09);
    this.playTone(1046.5, 1174.66, 0.24, 'triangle', 0.16, 0.18);
  }

  public victoryFanfare(): void {
    const melody: [number, number, number][] = [
      [523.25, 0.12, 0.0],
      [659.25, 0.12, 0.12],
      [783.99, 0.12, 0.24],
      [1046.5, 0.22, 0.36],
      [880.0, 0.12, 0.58],
      [1046.5, 0.45, 0.72],
    ];
    for (const [freq, dur, delay] of melody) {
      this.playTone(freq, freq, dur, 'triangle', 0.16, delay);
      this.playTone(freq * 0.5, freq * 0.5, dur, 'sine', 0.1, delay);
    }
  }

  public eliminationSound(): void {
    this.playTone(392, 349.23, 0.18, 'triangle', 0.14, 0);
    this.playTone(349.23, 311.13, 0.18, 'triangle', 0.14, 0.18);
    this.playTone(293.66, 220.0, 0.38, 'sawtooth', 0.11, 0.36);
  }
}

export const arcadeAudio = new ArcadeAudio();
