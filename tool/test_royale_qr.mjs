// Run against a local web build with Supabase Realtime enabled.
// npm.cmd --prefix tool run test:royale:qr -- http://127.0.0.1:53518/MathHUB/
// Append --start to swap languages and verify early revocation when play starts.
// Add --scanner to test image selection and a synthetic camera without a webcam.
import assert from 'node:assert/strict';
import { chromium } from 'playwright';
import { PNG } from 'pngjs';
import jsQR from 'jsqr';

const base = new URL(process.argv[2]);
const start = process.argv.includes('--start');
const browser = await chromium.launch({
  args: ['--disable-background-timer-throttling', '--disable-renderer-backgrounding'],
});
const errors = [];
const button = (p, name) => p.getByRole('button', { name, exact: true }).first();
const arena = p => p.locator('mathhub-royale');
const action = (p, act) => arena(p).locator('[data-act="' + act + '"]');
async function open(url, english) {
  const p = await browser.newPage({
    viewport: english ? { width: 390, height: 844 } : { width: 360, height: 800 },
    hasTouch: true,
  });
  p.on('pageerror', error => errors.push(error.message));
  p.setDefaultTimeout(20000);
  if (english) await p.addInitScript(() => {
    localStorage.setItem('flutter.mathhub.english', 'true');
  });
  await p.goto(url.href, { waitUntil: 'domcontentloaded' });
  await p.locator('flutter-view').waitFor({ timeout: 45000 });
  await p.locator('#splash').waitFor({ state: 'detached', timeout: 45000 });
  await p.locator('flt-semantics-placeholder').first().evaluate(el => el.click());
  return p;
}
async function scan(host) {
  const qr = arena(host).locator('.qr svg');
  await qr.waitFor();
  const png = PNG.sync.read(await qr.screenshot());
  const decoded = jsQR(new Uint8ClampedArray(png.data), png.width, png.height);
  assert.ok(decoded, 'The QR must decode at phone size');
  const link = new URL(decoded.data);
  assert.equal(link.origin + link.pathname, base.origin + base.pathname);
  assert.match(link.hash, /^#\/royale\?invite=[0-9a-f]{32}\.\d{13}$/);
  return link;
}
async function scanInApp(host, link, english) {
  const png = await arena(host).locator('.qr svg').screenshot();
  const guest = await open(new URL('#/royale', base), english);
  const label = (ms, en) => english ? en : ms;
  // First check the camera-denied path, then feed the same QR from a
  // canvas-backed video track. No physical device permission is required.
  await guest.evaluate(data => {
    let calls = 0;
    navigator.mediaDevices.getUserMedia = async () => {
      if (++calls === 1) throw new DOMException('Denied', 'NotAllowedError');
      const canvas = document.createElement('canvas');
      canvas.width = canvas.height = 480;
      const ctx = canvas.getContext('2d');
      const img = new Image();
      img.src = 'data:image/png;base64,' + data;
      await img.decode();
      const stream = canvas.captureStream(10);
      window.testTrack = stream.getVideoTracks()[0];
      const id = setInterval(() => {
        if (window.testTrack.readyState === 'ended') clearInterval(id);
        else if (window.showQr) ctx.drawImage(img, 0, 0, 480, 480);
        else ctx.fillRect(0, 0, 480, 480);
      }, 90);
      return stream;
    };
  }, png.toString('base64'));
  const toggle = button(guest, label('Imbas QR', 'Scan QR'));
  const manual = button(guest, label('Masukkan kod bilik', 'Enter room code'));
  await button(guest, label('Main dengan kawan', 'Play with friends')).tap();
  await guest.mouse.move(175, 590);
  await guest.mouse.wheel(0, 425);
  await toggle.tap();
  await button(guest, label('Cuba kamera lagi', 'Retry camera')).waitFor();
  const chooser = guest.waitForEvent('filechooser');
  await button(guest, label('Pilih gambar QR', 'Choose QR image')).tap();
  await (await chooser).setFiles({name:'qr.png', mimeType:'image/png', buffer: png});
  await guest.waitForURL(link.href);
  await manual.tap();
  await guest.waitForURL(new URL('#/royale', base).href);
  await toggle.tap();
  await guest.waitForFunction(() => window.testTrack?.readyState === 'live');
  await manual.tap();
  await guest.waitForFunction(() => window.testTrack?.readyState === 'ended');
  await guest.evaluate(() => window.showQr = true);
  await toggle.tap();
  await guest.waitForURL(link.href);
  await guest.waitForFunction(() => window.testTrack?.readyState === 'ended');
  console.log('PASS image fallback, camera scan, track stopped after toggle and success');
  return guest;
}
try {
  const host = await open(new URL('#/royale', base), start);
  await button(host, start ? 'Play with friends' : 'Main dengan kawan').tap();
  await button(host, start ? 'Create room' : 'Cipta bilik').tap();
  const manual = await arena(host).locator('code').textContent();
  assert.ok(await action(host, 'copy').isVisible());
  const before = Date.now();
  await action(host, 'qr').tap();
  const link = await scan(host);
  const deadline = Number(link.hash.split('.').at(-1));
  assert.ok(deadline >= before + 120000 && deadline <= Date.now() + 120000);
  assert.ok(!link.href.includes(manual));
  assert.equal(await arena(host).locator('code').count(), 0);
  await action(host, 'qr-back').tap();
  await action(host, 'qr').tap();
  assert.equal((await scan(host)).href, link.href);
  console.log('PASS phone QR, two minutes, reopening keeps original expiry');
  const guest = process.argv.includes('--scanner')
    ? await scanInApp(host, link, !start)
    : await open(link, !start);
  await button(guest, start ? 'Sertai bilik' : 'Join room').tap();
  try {
    await arena(guest).locator('.person').nth(1).waitFor();
  } catch (error) {
    const roomTitle = arena(guest).locator('article h1');
    console.error('Guest stage:', await roomTitle.count() ? await roomTitle.textContent() : 'invitation', errors);
    throw error;
  }
  assert.equal(await arena(guest).locator('code').textContent(), manual);
  await action(host, 'qr-back').tap();
  await arena(host).locator('.person').nth(1).waitFor();
  await action(host, 'qr').tap();
  assert.equal((await scan(host)).href, link.href);
  console.log('PASS two browser sessions in the same room via scanned QR');
  if (start) {
    await action(host, 'qr-back').tap();
    await action(host, 'start').tap();
    await arena(guest).locator('canvas').waitFor();
    const late = await open(link, true);
    await button(late, 'Join room').tap();
    await late.getByText(/Invitation unavailable/).first().waitFor();
    assert.equal(await arena(late).count(), 0);
    assert.deepEqual(errors, []);
    console.log('PASS starting the match revoked the active invitation');
  } else {
    await arena(host).getByText('Kod QR sudah tamat tempoh.').waitFor({ timeout: 125000 });
    assert.equal(await arena(host).locator('.qr').count(), 0);
    assert.ok(Date.now() >= deadline);
    const expired = await open(link, true);
    await expired.getByText(/QR code is invalid or has expired/).first().waitFor();
    assert.equal(await button(expired, 'Join room').count(), 0);
    await button(expired, 'Enter room code').tap();
    await expired.getByRole('textbox', { name: 'Room code' }).first().waitFor();
    await action(host, 'qr').tap();
    assert.notEqual((await scan(host)).href, link.href);
    const edited = new URL(link);
    edited.hash = edited.hash.replace(/\d{13}$/, String(Date.now() + 120000));
    const late = await open(edited, true);
    await button(late, 'Join room').tap();
    await late.getByText(/Invitation unavailable/).first().waitFor();
    assert.equal(await arena(late).count(), 0);
    await action(host, 'qr-back').tap();
    assert.equal(await arena(host).locator('code').textContent(), manual);
    await action(guest, 'exit').tap();
    await action(host, 'exit').tap();
    assert.deepEqual(errors, []);
    console.log('PASS expiry, renewal, manual fallback and edited timestamp rejected');
  }
} finally {
  await browser.close();
}
