// A public endpoint URL is safe in the page. The permanent TURN key is not.
const fallback = { urls: 'stun:stun.cloudflare.com:3478' };
const cloudflare = /^(?:turn:turn\.cloudflare\.com:(?:(?:3478|443)\?transport=udp|(?:3478|80)\?transport=tcp)|turns:turn\.cloudflare\.com:(?:5349|443)\?transport=tcp)$/;
const local = /^turn:127\.0\.0\.1:\d{1,5}\?transport=udp$/;
// Multiple rooms opening in the same tab can request the same configuration
// concurrently. Share only the pending request, never separate relay policies.
const inFlight = new Map<string, Promise<RTCConfiguration>>();

// The preview has a separate relay for browsers/networks without WebRTC.
// A forced TURN test must never pass by taking this route.
export function localSocket() {
  const meta = document.querySelector<HTMLMetaElement>('meta[name="mathhub-turn"]');
  if (location.origin === 'http://127.0.0.1:54125' && meta?.dataset.policy !== 'relay' &&
      meta?.content === 'http://127.0.0.1:54130/ice') return 'ws://127.0.0.1:54130/pair';
}

export function turnConfig() {
  const meta = document.querySelector<HTMLMetaElement>('meta[name="mathhub-turn"]');
  if (!meta?.content) return;
  let endpoint: URL;
  try { endpoint = new URL(meta.content, document.baseURI); } catch { return; }
  const loopback = ['localhost', '127.0.0.1'].includes(location.hostname) &&
    ['localhost', '127.0.0.1'].includes(endpoint.hostname);
  if (!loopback && endpoint.protocol !== 'https:') return;
  // Relay-only mode is for a deliberate transport test, never a URL parameter.
  const relayOnly = meta.dataset.policy === 'relay';
  let cached: RTCConfiguration | undefined, refresh = 0;
  const requestKey = JSON.stringify([endpoint.href, relayOnly]);

  async function load(): Promise<RTCConfiguration> {
    const controller = new AbortController();
    const timer = window.setTimeout(() => controller.abort(), 3500);
    try {
      const response = await fetch(endpoint, {
        method: 'POST', cache: 'no-store', credentials: 'omit', redirect: 'error',
        signal: controller.signal,
      });
      if (!response.ok) throw Error('TURN unavailable');
      const body = await response.json();
      if (!Array.isArray(body.iceServers) || !Number.isInteger(body.ttl) || body.ttl < 120) throw Error('TURN config');
      const servers: RTCIceServer[] = [];
      for (const server of body.iceServers.slice(0, 6)) {
        if (!server || typeof server.username !== 'string' || !server.username ||
            typeof server.credential !== 'string' || !server.credential) continue;
        const urls = (Array.isArray(server.urls) ? server.urls : [server.urls])
          .filter((url: unknown) => typeof url === 'string' && (cloudflare.test(url) || (loopback && local.test(url))));
        if (urls.length) servers.push({ urls, username: server.username, credential: server.credential });
      }
      if (!servers.length) throw Error('No TURN servers');
      refresh = Date.now() + (Math.min(3600, body.ttl) - 60) * 1000;
      return cached = {
        iceServers: relayOnly ? servers : [fallback, ...servers],
        iceTransportPolicy: relayOnly ? 'relay' : 'all',
      };
    } catch {
      if (relayOnly) throw Error('Relay unavailable');
      // A temporary outage must not block a classroom on the same LAN.
      refresh = Date.now() + 10000;
      return cached = { iceServers: [fallback] };
    } finally {
      clearTimeout(timer);
    }
  }
  return () => {
    if (cached && Date.now() < refresh) return Promise.resolve(cached);
    const pending = inFlight.get(requestKey);
    if (pending) return pending;
    const request = load().finally(() => inFlight.delete(requestKey));
    inFlight.set(requestKey, request);
    return request;
  };
}
