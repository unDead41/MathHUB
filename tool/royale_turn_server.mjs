// Local companion for a Flutter preview. Keep the permanent key in the
// server process and only expose short-lived credentials to the preview.
import { createServer } from 'node:http';
import { resolve, sep } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { readFile, writeFile, realpath } from 'node:fs/promises';
import { WebSocketServer, WebSocket } from 'ws';

const ttl = 3600;
export async function issueCredentials(env = process.env, send = fetch) {
  const { TURN_KEY_ID: id, TURN_KEY_API_TOKEN: secret } = env;
  if (!/^[a-f0-9]{32}$/i.test(id || '') || !secret) throw Error('TURN key unavailable');
  const res = await send('https://rtc.live.cloudflare.com/v1/turn/keys/' + id + '/credentials/generate-ice-servers', {
    method: 'POST',
    headers: { Authorization: 'Bearer ' + secret, 'Content-Type': 'application/json' },
    body: JSON.stringify({ ttl }), redirect: 'error', signal: AbortSignal.timeout(3000),
  });
  if (!res.ok) throw Error('TURN credential request failed');
  const response = await res.json();
  if (!Array.isArray(response.iceServers)) throw Error('Unexpected TURN response');
  const iceServers = response.iceServers.flatMap(({urls, username, credential}) => {
    if (!username || !credential || typeof username !== 'string' || typeof credential !== 'string') return [];
    const safe = [urls].flat().filter(url => typeof url === 'string' &&
      /^turns?:turn\.cloudflare\.com:(3478|5349|443|80)\?transport=(udp|tcp)$/.test(url));
    return safe.length ? [{ urls: safe, username, credential }] : [];
  });
  if (!iceServers.length) throw Error('No TURN credentials');
  return { ttl, iceServers };
}

export function previewServer(origin, issue = () => issueCredentials(), port = 54130) {
  if (!/^http:\/\/(?:127\.0\.0\.1|localhost):\d+$/.test(origin)) throw Error('Expected a local preview');
  let reset = 0, requests = 0;
  const http = createServer(async (req, res) => {
    const reject = (code) => { res.writeHead(code); res.end(); };
    res.setHeader('Cache-Control', 'no-store');
    if (req.headers.host !== '127.0.0.1:' + req.socket.localPort || req.headers.origin !== origin) return reject(403);
    if (req.url !== '/ice' || req.method !== 'POST') return reject(404);
    res.setHeader('Access-Control-Allow-Origin', origin);
    if (Date.now() >= reset) { requests = 0; reset = Date.now() + 60000; }
    if (++requests > 60) return reject(429);
    try {
      const credentials = await issue();
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(credentials));
    } catch {
      reject(503);
    }
  });
  // Local-only backup for a pair that cannot open a WebRTC data channel.
  // Pair tokens are never placed in a URL or copied to disk.
  const sockets = new WebSocketServer({noServer: true, maxPayload: 128 * 1024, perMessageDeflate: false});
  const pairs = new Map();
  http.on('upgrade', (req, socket, head) => {
    if (req.headers.host !== '127.0.0.1:' + req.socket.localPort || req.headers.origin !== origin ||
        req.url !== '/pair' || sockets.clients.size >= 80) return socket.destroy();
    sockets.handleUpgrade(req, socket, head, ws => {
      let pair, key, side;
      const timer = setTimeout(() => { if (!pair?.[1 - side]) ws.terminate(); }, 12000);
      ws.on('error', () => ws.terminate());
      ws.on('close', () => {
        clearTimeout(timer);
        if (!pair || pairs.get(key) !== pair) return;
        pairs.delete(key);
        pair[1 - side]?.close();
      });
      ws.on('message', (data, binary) => {
        if (!pair) {
          if (binary || data.length !== 33 || !/^[01][0-9a-f]{32}$/.test(data.toString())) return ws.close();
          key = data.toString().slice(1);
          side = Number(data.toString()[0]);
          const waiting = pairs.get(key) ?? [];
          if (waiting[side]) return ws.close();
          pair = waiting;
          pair[side] = ws;
          pairs.set(key, pair);
          if (pair[1 - side]) pair.forEach(client => client.send('paired'));
          return;
        }
        const other = pair[1 - side];
        if (!other || other.readyState !== WebSocket.OPEN || (side === 1 && (binary || data.length > 4096)))
          return ws.close();
        if (other.bufferedAmount < 128 * 1024) other.send(data, {binary});
      });
    });
  });
  http.on('close', () => {
    for (const ws of sockets.clients) ws.terminate();
    sockets.close();
  });
  return http.listen(port, '127.0.0.1');
}

// Only a generated copy inside build/ may be configured or served. Never
// embed the loopback endpoint in the distributable web/index.html.
export async function servePreview(folder, port = 54125) {
  const build = await realpath(fileURLToPath(new URL('../build/', import.meta.url)));
  const servedir = await realpath(folder);
  if (!servedir.startsWith(build + sep)) throw Error('Expected a local Flutter build under build/');
  const index = resolve(servedir, 'index.html');
  if (await realpath(index) !== index) throw Error('Expected a regular index.html');
  const html = await readFile(index, 'utf8');
  if (!html.includes('<base href="/">') || !html.includes('<meta name="mathhub-turn"'))
    throw Error('Rebuild Flutter for a local root URL before starting TURN');
  const { context } = await import('esbuild');
  const ctx = await context({});
  try {
    await ctx.serve({ servedir, host: '127.0.0.1', port });
    await writeFile(index, html.replace(/<meta name="mathhub-turn"[^>]*>/,
      '<meta name="mathhub-turn" content="http://127.0.0.1:54130/ice">'));
    return ctx;
  } catch (error) {
    await ctx.dispose();
    throw error;
  }
}

if (process.argv[1] && pathToFileURL(resolve(process.argv[1])).href === import.meta.url) {
  if (!process.env.TURN_KEY_ID || !process.env.TURN_KEY_API_TOKEN) throw Error('Set TURN_KEY_ID and TURN_KEY_API_TOKEN in the server environment');
  const key = { TURN_KEY_ID: process.env.TURN_KEY_ID, TURN_KEY_API_TOKEN: process.env.TURN_KEY_API_TOKEN };
  delete process.env.TURN_KEY_ID;
  delete process.env.TURN_KEY_API_TOKEN;
  const origin = process.env.ROYALE_ORIGIN ?? 'http://127.0.0.1:54125';
  if (process.argv[2]) {
    await servePreview(process.argv[2]);
    console.log('MathHUB local preview ' + origin + '/#/royale');
  }
  previewServer(origin, () => issueCredentials(key)).on('listening', () => console.log('Local TURN credential service ready'));
}
