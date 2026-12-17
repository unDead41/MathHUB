import assert from 'node:assert/strict'
import { devices, webkit } from 'playwright'

// Run against a release build served at / or /MathHUB/. The visual viewport
// is simulated. Only a physical Apple device can confirm the system keyboard.
const base = new URL(process.argv[2] ?? 'http://127.0.0.1:53213/')
const browser = await webkit.launch()

async function check(tablet) {
  const page = await browser.newPage({
    ...devices[tablet ? 'iPad Pro 11' : 'iPhone 13'],
    deviceScaleFactor: 1,
    viewport: tablet ? { width: 834, height: 1194 } : { width: 390, height: 844 },
  })
  const errors = []
  const calls = []
  page.on('pageerror', error => errors.push(error.message))
  await page.addInitScript(isTablet => {
    Object.defineProperty(navigator, 'platform', { get: () => isTablet ? 'iPad' : 'iPhone' })
    Object.defineProperty(navigator, 'maxTouchPoints', { get: () => 5 })
    window.editorTapped = false
    window.addEventListener('touchstart', event => {
      if (event.target.tagName === 'TEXTAREA') window.editorTapped = true
    }, true)
  }, tablet)
  await page.goto(base.href)
  await page.locator('flutter-view').waitFor()
  await page.locator('#splash').waitFor({ state: 'detached' })
  await page.waitForTimeout(1100)
  await page.touchscreen.tap(tablet ? 548 : 174, 31)
  const field = page.locator('textarea[enterkeyhint="send"]')
  await field.waitFor()
  await page.waitForTimeout(450)
  const tapField = async () => {
    const box = await field.boundingBox()
    await page.touchscreen.tap(box.x + 32, box.y + 18)
    await page.waitForFunction(() => window.editorTapped && document.activeElement.tagName === 'TEXTAREA')
  }
  const resize = async height => {
    await page.evaluate(value => {
      if (value) Object.defineProperty(visualViewport, 'height', { value, configurable: true })
      else delete visualViewport.height
      visualViewport.dispatchEvent(new Event('resize'))
    }, height)
    await page.waitForTimeout(500)
  }
  page.on('request', request => {
    if (/emberlyn-study|emberlyn-luna|api\.openai\.com/.test(request.url())) calls.push(request.url())
    if (/wikipedia\.org|generativelanguage\.googleapis\.com|CheckPrivate123/i.test(request.url() + (request.postData() ?? ''))) {
      errors.push('unexpected chat request')
    }
  })
  // Leave keyboard focus on a Flutter action before tapping the native editor.
  // insertText alone bypasses the Space keydown that used to activate it.
  await page.keyboard.press('Tab')
  await page.waitForTimeout(250)
  await tapField()
  await page.keyboard.type('Apa')
  await page.keyboard.press('Space')
  await page.keyboard.type('itu')
  assert.equal(await field.inputValue(), 'Apa itu')
  await page.keyboard.press('ArrowLeft')
  await page.keyboard.press('Space')
  assert.equal(await field.inputValue(), 'Apa it u')
  await page.keyboard.press('Backspace')
  assert.equal(await field.inputValue(), 'Apa itu')
  await field.fill('')
  await page.keyboard.insertText('Kandungan 18+ tentang algebra CheckPrivate123')
  await page.keyboard.press('Enter')
  await page.waitForTimeout(600)
  assert.equal(await field.inputValue(), '')
  assert.deepEqual(calls, [])
  assert(await field.evaluate(el => document.activeElement === el))
  // Choose offline before sending any test content. The blocked request
  // above must never open the GPT consent dialog or reach a provider.
  const mode = await field.boundingBox()
  await page.touchscreen.tap(mode.x + 24, mode.y - 23)
  await page.waitForTimeout(400)
  await tapField()
  await page.keyboard.type('Kenapa bola')
  await page.keyboard.press('Space')
  assert.equal(await field.inputValue(), 'Kenapa bola ')
  const height = tablet ? 740 : 325
  await resize(height)
  const box = await field.boundingBox()
  assert(box.y + box.height <= height + 1)
  assert(await field.evaluate(el => document.activeElement === el && !el.readOnly))
  await page.keyboard.insertText('jatuh ke tanah? CheckPrivate123')
  assert.equal(await field.inputValue(), 'Kenapa bola jatuh ke tanah? CheckPrivate123')
  await page.keyboard.press('Enter')
  await page.waitForTimeout(650)
  await resize(null)
  assert.equal(await field.inputValue(), '')
  await page.context().setOffline(true)
  await tapField()
  await page.keyboard.insertText('Terangkan algebra')
  await page.waitForTimeout(350)
  const send = await field.boundingBox()
  await page.touchscreen.tap(send.x + send.width + 24, send.y + send.height - 24)
  await page.waitForTimeout(750)
  assert.equal(await field.inputValue(), '')
  assert.deepEqual(calls, [])
  assert.deepEqual(errors, [])
  console.log('PASS', tablet ? 'iPad' : 'iPhone', 'Space, caret editing, filter, touch, resize, local answer and a second send offline')
  await page.close()
}

try {
  await check(false)
  await check(true)
} finally {
  await browser.close()
}
