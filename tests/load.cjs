// What scripts/load.html shows while the game arrives, with a pretended engine:
// the count of the download, the preparation, a phone held upright, and the
// browsers that cannot run the game, which must be told at once.
// usage: node tests/load.cjs http://127.0.0.1:PORT/ [folder for pictures]
const { chromium } = require('playwright')
// It takes the files as the real one and is led by the test from there.
const ENGINE = `class Engine {
  init() { return fetch('index.wasm').then(r => r.arrayBuffer()).then(() => { if (window.broken) return new Promise(() => { Promise.reject(broken()) }) }) }
  preloadFile(file) { return fetch(file).then(r => r.arrayBuffer()) }
  async start() { window.told = document.getElementById('status-step').textContent; if (!window.plain) veilLoad.step(0,40) }
}`
;(async () => {
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM || '/usr/bin/chromium', args: ['--enable-unsafe-swiftshader'] })
  const open = async (before, look = {}) => {
    const page = await (await browser.newContext({ viewport: { width: 956, height: 440 }, ...look })).newPage()
    page.errors = []
    page.on('pageerror', e => page.errors.push(e.message))
    await page.addInitScript(() => { try { localStorage.setItem('veil-adult','1') } catch (e) {} })
    if (before) await page.addInitScript(before)
    await page.route('**/index.js', route => route.fulfill({ contentType: 'text/javascript', body: ENGINE }))
    return page
  }
  const text = (page, id) => page.locator(`#${id}`).textContent()
  const see = async (page, id) => {
    // On top of everything, not only present.
    const top = await page.evaluate(id => {
      const e = document.getElementById(id), r = e.getBoundingClientRect()
      return r.width > 0 && r.top >= 0 && r.bottom <= innerHeight && e.contains(document.elementFromPoint(r.x+r.width/2, r.y+r.height/2))
    }, id)
    if (!top) throw Error(`#${id} cannot be seen`)
  }
  const picture = async (page, name) => { if (process.argv[3]) await page.screenshot({ path: `${process.argv[3]}/${name}.png` }) }
  try {
    for (const [name, look] of [['wide', {}], ['upright', { viewport: { width: 393, height: 700 }, hasTouch: true, isMobile: true }]]) {
      const page = await open(null, look)
      // The last part waits, so that the count can be read.
      let go
      const held = new Promise(done => { go = done })
      await page.route('**/*.pck.2', async route => { await held; await route.continue() })
      await page.goto(process.argv[2])
      await page.waitForFunction(() => /^[5-9]\d%/.test(document.getElementById('status-detail').textContent), null, { timeout: 30000 })
      if (!/^\d+% • \d+ di \d{3} MB/.test(await text(page, 'status-detail'))) throw Error(await text(page, 'status-detail'))
      if (Number(await page.getAttribute('#status-bar', 'aria-valuenow')) < 50) throw Error('The bar does not follow')
      for (const id of ['status-step', 'status-bar', 'status-detail']) await see(page, id)
      if (await page.locator('#status-turn').isVisible() !== (name === 'upright')) throw Error(`${name}: the word about turning the phone`)
      await picture(page, `${name}-download`)
      go()
      if (name === 'upright') {
        // The engine must not start before the phone is turned.
        await page.waitForFunction(() => /Gira il telefono/.test(document.getElementById('status-detail').textContent), null, { timeout: 30000 })
        await page.waitForTimeout(1500)
        if (await page.evaluate(() => window.told)) throw Error('The engine starts on an upright phone')
        for (const id of ['status-detail', 'status-hint']) await see(page, id)
        await picture(page, 'upright-turn')
        // The word of the phone comes before the new width: not yet.
        await page.evaluate(() => { Object.defineProperty(window, 'orientation', { configurable: true, value: 90 }) })
        await page.waitForTimeout(1200)
        if (await page.evaluate(() => window.told)) throw Error('The engine starts before the page is wide')
        await page.setViewportSize({ width: 700, height: 393 })
      }
      await page.waitForFunction(() => window.told, null, { timeout: 30000 })
      if (!/^2 di 2/.test(await page.evaluate(() => told))) throw Error('The engine starts before the page says so')
      await page.evaluate(() => veilLoad.step(10,40))
      if (await text(page, 'status-detail') !== '25%') throw Error('The preparation is not counted')
      await see(page, 'status-bar')
      await picture(page, `${name}-prepare`)
      await page.evaluate(() => veilLoad.done())
      await page.waitForFunction(() => !document.getElementById('status'), null, { timeout: 5000 })
      if (page.errors.length) throw Error(page.errors.join('\n'))
      await page.context().close()
    }
    // A phone that cannot be turned: a touch is enough. If it turns after all, the
    // page stays as it is while the engine starts, and only its top is seen.
    const still = await open(null, { viewport: { width: 393, height: 700 }, hasTouch: true, isMobile: true })
    await still.goto(process.argv[2])
    await still.locator('#status-work button').click({ timeout: 30000 })
    await still.waitForFunction(() => window.told, null, { timeout: 10000 })
    if (await still.locator('#status-work button').count()) throw Error('The button stays')
    const low = await still.evaluate(() => Math.max(...['status-step', 'status-bar', 'status-detail', 'status-hint'].map(id => document.getElementById(id).getBoundingClientRect().bottom)))
    if (low > 300) throw Error(`Upright, the preparation reaches ${low}`)
    await picture(still, 'still')
    await still.context().close()
    // A page that never becomes wide, though the phone says that it was turned.
    const late = await open(() => { Object.defineProperty(window, 'orientation', { configurable: true, value: 90 }) }, { viewport: { width: 393, height: 700 }, hasTouch: true, isMobile: true })
    await late.goto(process.argv[2])
    await late.waitForFunction(() => window.told, null, { timeout: 30000 })
    await late.context().close()
    // A game without an overture, as in a group.
    const plain = await open(() => { window.plain = true })
    await plain.goto(process.argv[2])
    await plain.waitForFunction(() => !document.getElementById('status'), null, { timeout: 30000 })
    await plain.context().close()
    // Told at once, without downloading anything.
    const phone = { userAgent: 'Mozilla/5.0 (Linux; Android 14; Mobile; rv:110.0) Gecko/110.0 Firefox/110.0' }
    for (const [name, before, words, look] of [
      ['unpacked', () => { delete window.DecompressionStream }, /troppo vecchio/, phone],
      ['blocked', () => { delete window.WebAssembly }, /isolamento/],
      ['old', () => { WebAssembly.validate = () => false }, /troppo vecchio/],
      ['flat', () => { const get = HTMLCanvasElement.prototype.getContext; HTMLCanvasElement.prototype.getContext = function (kind, ...rest) { return kind === 'webgl2' ? null : get.call(this, kind, ...rest) } }, /accelerazione hardware/],
    ]) {
      const page = await open(before, look), asked = []
      page.on('request', r => { if (/wasm|pck/.test(r.url())) asked.push(r.url()) })
      await page.goto(process.argv[2])
      await page.locator('#status-notice').waitFor({ state: 'visible', timeout: 10000 })
      const said = await text(page, 'status-notice')
      if (!words.test(said) || asked.length) throw Error(`${name}: ${said} ${asked}`)
      await see(page, 'status-notice')
      await picture(page, name)
      await page.context().close()
    }
    // What the engine keeps for itself, and a page that this browser cannot read.
    for (const [name, before, words] of [
      ['compile', () => { window.broken = () => new WebAssembly.CompileError('unknown opcode') }, /troppo vecchio/],
      ['memory', () => { window.broken = () => new RangeError('Out of memory') }, /memoria/],
      ['other', () => { window.broken = () => new Error('qualcosa') }, /foto di questa schermata.*qualcosa/],
    ]) {
      const page = await open(before)
      await page.goto(process.argv[2])
      await page.locator('#status-notice').waitFor({ state: 'visible', timeout: 30000 })
      if (!words.test(await text(page, 'status-notice'))) throw Error(`${name}: ${await text(page, 'status-notice')}`)
      await see(page, 'status-notice')
      await picture(page, name)
      await page.context().close()
    }
    const torn = await open()
    await torn.route('**/index.js', route => route.abort())
    await torn.goto(process.argv[2])
    await torn.locator('#status-notice').waitFor({ state: 'visible', timeout: 10000 })
    if (!/index\.js/.test(await text(torn, 'status-notice'))) throw Error(await text(torn, 'status-notice'))
    console.log('PASS load')
  } finally { await browser.close() }
})().catch(e => { console.error(e); process.exit(1) })
