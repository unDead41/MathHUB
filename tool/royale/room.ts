import { TOTAL_PLAYERS } from './constants';
import type { Match } from './match';
import { localSocket, turnConfig } from './turn';

type Signal = {
  kind: 'offer' | 'answer' | 'reject';
  from: string;
  to?: string;
  sdp?: string;
  inflate?: boolean;
  pair?: string;
  socket?: boolean;
  reason?: 'full' | 'started' | 'rtc';
};

type Link = {
  id: string;
  pc: RTCPeerConnection | null;
  channel: RTCDataChannel | WebSocket;
  pair?: string;
  inflate: boolean;
  ready: boolean;
  alarm: number;
  answer?: Signal;
  decoding: Promise<void>;
};

const peerPattern = /^[a-f0-9]{24}$/;
const maxSize = 128 * 1024;
const setupMs = 22000;
// Rejoining a known seat must finish before Match's 9.5 s inactivity limit.
const reconnectMs = 6000;

// Gather once instead of broadcasting every ICE candidate. A slow or
// blocked STUN server must not prevent a local-network connection.
async function description(pc: RTCPeerConnection, offer: boolean) {
  await pc.setLocalDescription(offer ? await pc.createOffer() : await pc.createAnswer());
  if (pc.iceGatheringState !== 'complete') {
    await new Promise<void>((resolve) => {
      const done = () => {
        pc.removeEventListener('icegatheringstatechange', check);
        clearTimeout(timer);
        resolve();
      };
      const check = () => {
        if (pc.iceGatheringState === 'complete') done();
      };
      const relay = pc.getConfiguration().iceServers?.some(s =>
        [s.urls].flat().some(url => url.startsWith('turn:') || url.startsWith('turns:')));
      const timer = window.setTimeout(done, relay ? 4400 : 2400);
      pc.addEventListener('icegatheringstatechange', check);
      check();
    });
  }
  const sdp = pc.localDescription?.sdp;
  if (!sdp || !sdp.includes('a=candidate:')) throw Error('ICE');
  if (pc.getConfiguration().iceTransportPolicy === 'relay' && !sdp.includes(' typ relay')) throw Error('TURN');
  return sdp;
}

async function compress(raw: string) {
  const body = new Blob([raw]).stream().pipeThrough(new CompressionStream('deflate'));
  return new Response(body).arrayBuffer();
}

async function decompress(data: ArrayBuffer) {
  const reader = new Blob([data]).stream().pipeThrough(new DecompressionStream('deflate')).getReader();
  const utf8 = new TextDecoder();
  let size = 0, text = '';
  for (;;) {
    const result = await reader.read();
    if (result.done) return text + utf8.decode();
    size += result.value.byteLength;
    if (size > maxSize) {
      await reader.cancel();
      throw Error('frame too large');
    }
    text += utf8.decode(result.value, { stream: true });
  }
}

// One star, not a mesh. No player ever forwards a packet from another
// player. The only messages crossing Supabase are invitation and setup.
export class RoyaleRoom {
  private links = new Map<string, Link>();
  private closed = false;
  private retry = 0;
  private lostSignal = false;
  private packing = false;
  private revision = 0;
  private get host() { return this.match.cfg.host; }
  private get me() { return this.match.me.id; }
  get connected() { return [...this.links.values()].filter((p) => p.ready).length; }

  constructor(
    private match: Match,
    private emit: (message: string) => void,
    private iceServers?: RTCIceServer[],
  ) {
    this.ice = iceServers ? undefined : turnConfig();
    this.backup = iceServers ? undefined : localSocket();
  }
  private readonly ice: ReturnType<typeof turnConfig>;
  private readonly backup?: string;

  private async prepare(p: Link) {
    if (this.ice) {
      const config = await this.ice();
      if (this.active(p)) p.pc?.setConfiguration(config);
    }
    return this.active(p);
  }

  start() {
    if (typeof RTCPeerConnection !== 'function' && !this.backup) {
      this.match.status = 'rtc';
      return;
    }
    if (!this.host) void this.offer();
  }

  private signal(msg: Signal) {
    // Rejections and duplicate offers can be answered synchronously inside
    // Supabase's subscriber loop. Wait until it finishes iterating before
    // Flutter opens the recipient's outbound channel.
    queueMicrotask(() => {
      if (!this.closed) this.emit(JSON.stringify(msg));
    });
  }

  private async offer() {
    const pair = this.backup ? crypto.randomUUID().replaceAll('-', '') : undefined;
    let peer: Link | undefined;
    try {
      if (typeof RTCPeerConnection !== 'function') return this.switchToSocket('', pair);
      peer = this.create('', pair);
      if (!await this.prepare(peer)) return;
      const msg: Signal = {
        kind: 'offer', from: this.me, pair, inflate: typeof DecompressionStream === 'function',
        sdp: await description(peer.pc!, true),
      };
      if (!this.active(peer)) return;
      this.signal(msg);
      this.retry = window.setTimeout(() => {
        if (peer && this.active(peer) && !peer.id) this.signal(msg);
      }, this.ice ? 8500 : 4100);
    } catch {
      if (!peer || this.active(peer)) this.switchToSocket('', pair);
    }
  }

  private active(p: Link) {
    return !this.closed && this.links.get(this.host ? p.id : '') === p;
  }

  private switchToSocket(id: string, pair?: string, inflate = false) {
    if (this.closed) return;
    const old = this.links.get(this.host ? id : '');
    if (!this.backup || !pair || (old && old.pair !== pair)) {
      if (!this.host) this.fail('rtc');
      return;
    }
    if (old && !old.pc) return;
    if (old) this.remove(old, true);
    clearTimeout(this.retry);
    try {
      const peer = this.create(id, pair, true);
      peer.inflate = old?.inflate ?? inflate;
      if (this.host) {
        peer.answer = {kind: 'answer', from: this.me, to: id, socket: true, pair};
        this.signal(peer.answer);
      } else {
        this.signal({kind: 'offer', from: this.me, socket: true, pair,
          inflate: typeof DecompressionStream === 'function'});
      }
    } catch {
      if (this.host) this.match.dropPeer(id);
      else this.fail('rtc');
    }
  }

  private create(id: string, pair?: string, socket = false): Link {
    const pc = socket ? null : new RTCPeerConnection({
      iceServers: this.iceServers ?? [{ urls: 'stun:stun.cloudflare.com:3478' }],
    });
    const channel = pc ? pc.createDataChannel('royale-v2', { negotiated: true, id: 0 })
      : new WebSocket(this.backup!);
    const peer: Link = { id, pc, channel, pair, ready: false, inflate: false, alarm: 0, decoding: Promise.resolve() };
    this.links.set(this.host ? id : '', peer);
    const reconnecting = socket && this.match.roster.some(member => member.id === id);
    peer.alarm = window.setTimeout(() => {
      if (!this.active(peer) || peer.ready) return;
      if (this.host) this.remove(peer);
      else if (reconnecting) this.fail('closed');
      else this.fail(peer.id ? 'rtc' : this.lostSignal ? 'offline' : 'missing');
    }, reconnecting ? reconnectMs : this.ice ? setupMs : 15000);
    channel.binaryType = 'arraybuffer';
    const opened = () => {
      if (!this.active(peer)) return;
      clearTimeout(peer.alarm);
      peer.ready = true;
      if (!this.host) {
        clearTimeout(this.retry);
        this.match.connected();
      }
    };
    channel.onopen = () => {
      if (socket) channel.send((this.host ? '0' : '1') + pair);
      else opened();
    };
    channel.onmessage = ({ data }: MessageEvent) => {
      if (!this.active(peer)) return;
      if (socket && !peer.ready) {
        if (data === 'paired') opened();
        return;
      }
      // Clients can only send controls, hello and leave as small text messages.
      if (this.host) {
        if (typeof data === 'string' && data.length <= 1024 &&
            this.match.receive(data, peer.id) === 'left') this.remove(peer, true);
        return;
      }
      if (!(typeof data === 'string' ? data.length <= maxSize : data instanceof ArrayBuffer && data.byteLength <= maxSize)) return;
      // Preserve reliable delivery order even when inflating asynchronously.
      peer.decoding = peer.decoding.then(async () => {
        const raw = typeof data === 'string' ? data : await decompress(data);
        if (this.active(peer)) this.match.receive(raw, peer.id);
      }).catch(() => {});
    };
    const drop = () => {
      if (!this.active(peer)) return;
      // A peer switching transport can close SCTP before its offer arrives.
      // Keep its reserved seat until the matching backup offer is processed.
      if (pc && peer.pair && peer.id && (this.match.playing || this.match.status === 'waiting')) {
        peer.ready = false;
        window.setTimeout(() => {
          if (!this.active(peer)) return;
          if (this.match.status === 'closed' || (this.host && !this.match.roster.some(p => p.id === peer.id))) {
            this.remove(peer);
          } else {
            this.switchToSocket(peer.id, peer.pair);
          }
        }, 500);
        return;
      }
      if (this.host) this.remove(peer);
      else if (socket && !peer.id && channel.readyState === 3)
        this.fail(this.lostSignal ? 'offline' : 'missing');
      else this.fail(peer.ready || this.match.roster.length > 0 ? 'closed' : 'rtc');
    };
    if (pc) pc.onconnectionstatechange = () => {
      if (!this.active(peer)) return;
      if (pc.connectionState === 'failed' && pair) this.switchToSocket(peer.id, pair);
      else if (pc.connectionState === 'failed' || pc.connectionState === 'closed') drop();
      else if (pc.connectionState === 'disconnected' && pair && peer.ready) {
        window.setTimeout(() => {
          if (this.active(peer) && pc.connectionState === 'disconnected') this.switchToSocket(peer.id, pair);
        }, 1200);
      }
    };
    channel.onclose = drop;
    channel.onerror = drop;
    return peer;
  }

  async receive(raw: string) {
    if (this.closed || raw.length >= 24000) return;
    let msg: Signal;
    try { msg = JSON.parse(raw); } catch { return; }
    if (!msg || typeof msg.from !== 'string' || !peerPattern.test(msg.from) || msg.from === this.me) return;
    if (!this.host) {
      const p = this.links.get('');
      if (!p || msg.to !== this.me || (p.id && p.id !== msg.from)) return;
      if (msg.kind === 'answer' && msg.socket && p.pair && msg.pair === p.pair) {
        p.id = msg.from;
        if (p.pc) this.switchToSocket(p.id, p.pair);
        return;
      }
      if (p.id) return;
      if (msg.kind === 'reject') {
        this.fail(msg.reason === 'full' || msg.reason === 'started' ? msg.reason : 'rtc');
        return;
      }
      if (!p.pc || msg.kind !== 'answer' || typeof msg.sdp !== 'string') return;
      p.id = msg.from;
      clearTimeout(this.retry);
      try {
        await p.pc.setRemoteDescription({ type: 'answer', sdp: msg.sdp });
        if (p.pair && msg.pair === p.pair) {
          window.setTimeout(() => {
            if (this.active(p) && !p.ready) this.switchToSocket(p.id, p.pair);
          }, 5000);
        }
      } catch { if (this.active(p)) this.switchToSocket(p.id, p.pair); }
      return;
    }
    if (msg.kind !== 'offer' || msg.to != null || (!msg.socket && typeof msg.sdp !== 'string')) return;
    const pair = this.backup && typeof msg.pair === 'string' && /^[a-f0-9]{32}$/.test(msg.pair) ? msg.pair : undefined;
    const previous = this.links.get(msg.from);
    if (previous) {
      if (msg.socket && previous.pc && pair && pair === previous.pair)
        return this.switchToSocket(msg.from, pair);
      if (!previous.ready && previous.answer) this.signal(previous.answer);
      return;
    }
    const reject = (reason: Signal['reason']) =>
      this.signal({ kind: 'reject', from: this.me, to: msg.from, reason });
    if (this.match.playing) return reject('started');
    // Reserve seats before awaiting ICE so concurrent arrivals cannot overfill.
    if (this.links.size >= TOTAL_PLAYERS - 1) return reject('full');
    if (msg.socket || typeof RTCPeerConnection !== 'function') {
      if (pair) return this.switchToSocket(msg.from, pair, msg.inflate === true);
      return reject('rtc');
    }
    let p: Link | undefined;
    try {
      p = this.create(msg.from, pair);
      if (!await this.prepare(p)) return;
      p.inflate = msg.inflate === true;
      await p.pc!.setRemoteDescription({ type: 'offer', sdp: msg.sdp });
      const sdp = await description(p.pc!, false);
      if (!this.active(p)) return;
      p.answer = { kind: 'answer', from: this.me, to: msg.from, sdp, pair };
      this.signal(p.answer);
    } catch {
      if (p && !this.active(p)) return;
      if (pair) return this.switchToSocket(msg.from, pair, msg.inflate === true);
      if (p) this.remove(p);
      reject('rtc');
    }
  }

  signalError() {
    // Losing the rendezvous service doesn't end an established match.
    this.lostSignal = true;
    if (this.host && !this.connected && !this.match.playing) this.match.offline();
  }

  send(raw: string, kind: string, to?: string) {
    if (this.closed) return;
    const targets = [...this.links.values()].filter((p) => p.ready && (!to || p.id === to));
    if (!targets.length) return;
    const frame = kind === 'frame';
    const write = (p: Link, data: string | ArrayBuffer) => {
      if (!this.active(p) || (p.channel.readyState !== 'open' && p.channel.readyState !== 1)) return;
      // Do not queue stale positions behind a slow device.
      if (frame && p.channel.bufferedAmount > 16384) return;
      try {
        if (typeof data === 'string') p.channel.send(data);
        else p.channel.send(data);
      } catch {
        if (this.host) this.remove(p);
        else this.fail('closed');
      }
    };
    if (!frame || typeof CompressionStream !== 'function' || !targets.some(p => p.inflate)) {
      if (!frame) this.revision++;
      targets.forEach((p) => write(p, raw));
      return;
    }
    if (this.packing) return;
    this.packing = true;
    const rev = this.revision;
    // One encoding per snapshot, reused across all nineteen connections.
    void compress(raw).catch(() => raw).then((bytes) => {
      if (rev === this.revision) targets.forEach((p) => write(p, p.inflate ? bytes : raw));
    }).finally(() => { this.packing = false; });
  }

  private remove(p: Link, preserveSeat = false) {
    clearTimeout(p.alarm);
    this.links.delete(this.host ? p.id : '');
    if (this.host && !preserveSeat) this.match.dropPeer(p.id);
    p.channel.onmessage = p.channel.onopen = p.channel.onerror = p.channel.onclose = null;
    if (p.pc) p.pc.onconnectionstatechange = null;
    p.channel.close();
    p.pc?.close();
  }

  private fail(reason: Match['status']) {
    if (this.closed) return;
    if (this.match.status === 'waiting' || this.match.playing) this.match.status = reason;
    this.close();
  }

  close() {
    this.closed = true;
    clearTimeout(this.retry);
    for (const p of [...this.links.values()]) this.remove(p);
  }
}
