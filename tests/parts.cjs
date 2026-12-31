// The files of a staged site come through PARTS in scripts/public_web.py. Each
// must come back whole, also when a part fails, is cut short or stands still,
// going on from where it stopped. A network that stays away is told on the page
// and one touch goes on; a part that no longer exists opens the page again.
// What has arrived stays on a shelf of the browser: asked again it comes from
// there whole, the parts of older versions leave, a spoilt one is taken again.
// usage: node tests/parts.cjs http://127.0.0.1:PORT/
const { chromium } = require('playwright')
const { createHash } = require('node:crypto')
const { gunzipSync } = require('node:zlib')
;(async () => {
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM || '/usr/bin/chromium', args: ['--enable-unsafe-swiftshader'] })
  try {
    const page = await browser.newPage()
    await page.addInitScript(() => { try { localStorage.setItem('veil-adult','1') } catch (e) {} })
    // Only the page is needed here: without the engine nothing else asks for a file.
    await page.route('**/index.js', route => route.fulfill({ contentType: 'text/javascript',
      body: 'class Engine { init() { return new Promise(() => {}) } preloadFile() { return new Promise(() => {}) } }' }))
    await page.goto(process.argv[2])
    const packs = [...new Set((await page.content()).match(/veil-(phone-)?[0-9a-f]{16}\.pck/g))]
    if (packs.length !== 2) throw Error(`Expected two packs, found ${packs}`)
    const read = (name, where = page) => where.evaluate(async name => {
      const data = await (await fetch(name)).arrayBuffer()
      const sum = await crypto.subtle.digest('SHA-256', data)
      return [...new Uint8Array(sum)].map(b => b.toString(16).padStart(2, '0')).join('')
    }, name)
    const notice = page.locator('#status-notice')
    // Emptied from inside, so that the page keeps the shelf it has opened.
    const bare = () => page.evaluate(async () => { const c = await caches.open('veil-game'); for (const k of await c.keys()) await c.delete(k) })
    // What a request finds, one after the other; then the real file.
    const meet = async (url, answers, job) => {
      const ranges = []
      await bare()
      await page.route(`**/${url}`, route => {
        ranges.push(route.request().headers().range || '')
        const answer = answers.length ? answers.shift() : 'real'
        if (answer === 'real') return route.continue()
        if (answer !== 'silence') return route.fulfill(answer)
      })
      try { return await job(ranges) } finally { await page.unroute(`**/${url}`) }
    }
    const down = { status: 503, body: '' }
    for (const name of packs) {
      const whole = await read(name), url = `${name}.1`
      // The name is that of the bytes that travel; the game gets them opened.
      const sent = Buffer.concat(await Promise.all([...new Set((await page.content()).match(RegExp(`${name}\\.\\d+`, 'g')))].sort((a, b) => a.split('.').at(-1) - b.split('.').at(-1)).map(async part => (await page.request.get(new URL(part, process.argv[2]).href)).body())))
      const sum = data => createHash('sha256').update(data).digest('hex')
      if (!sum(sent).startsWith(name.match(/[0-9a-f]{16}/)[0])) throw Error(`${name} has the name of another content`)
      if (whole !== sum(name.startsWith('veil-phone-') ? gunzipSync(sent) : sent)) throw Error(`${name} came back different: ${whole}`)
      const bytes = await (await page.request.get(new URL(url, process.argv[2]).href)).body()
      const short = { status: 200, body: bytes.subarray(0, 5000) }
      const rest = { status: 206, headers: { 'Content-Range': `bytes 5000-${bytes.length - 1}/${bytes.length}` }, body: bytes.subarray(5000) }
      const same = async (fault, answers, asked) => meet(url, answers, async ranges => {
        if (await read(name) !== whole) throw Error(`${name}: not repaired after ${fault}`)
        if (asked && ranges[1] !== asked) throw Error(`${name}: after ${fault} asked for "${ranges[1]}"`)
      })
      await same('a missing answer', [down])
      await same('a short part', [short], 'bytes=5000-')
      await same('a short part and its rest', [short, rest], 'bytes=5000-')
      if (await notice.isVisible()) throw Error('A repaired download leaves a notice')
      await meet(url, [short, down, down, down], async () => {
        const answer = read(name)
        await notice.waitFor({ state: 'visible', timeout: 20000 })
        if (!/connessione/.test(await notice.textContent())) throw Error('No word about the connection')
        await notice.locator('button').click()
        if (await answer !== whole) throw Error(`${name}: not whole after the touch`)
        if (await notice.isVisible()) throw Error('The notice stays after the touch')
      })
    }
    // The program of the engine, that the engine itself would never ask again,
    // and a connection that stands still.
    const program = await read('index.wasm')
    await meet('index.wasm', [down, 'silence'], async ranges => {
      if (await read('index.wasm') !== program) throw Error('index.wasm: not repaired')
      if (ranges.length !== 3 || ranges.some(r => r)) throw Error(`index.wasm: asked ${JSON.stringify(ranges)}`)
    })
    // The shelf.
    await bare()
    await page.evaluate(async () => (await caches.open('veil-game')).put(new URL('kept/veil-old.pck.0', location.href).href, new Response('old')))
    await page.reload()
    const first = await read(packs[0])
    const shelf = () => page.evaluate(async () => (await (await caches.open('veil-game')).keys()).map(k => k.url.split('/kept/')[1]))
    const there = await shelf()
    if (there.includes('veil-old.pck.0') || !there.includes(`${packs[0]}.0`)) throw Error(`On the shelf: ${there}`)
    let asked = 0
    await page.route(`**/${packs[0]}.*`, route => { asked++; return route.continue() })
    await page.reload()
    if (await read(packs[0]) !== first || asked) throw Error(`After opening again it asked ${asked} parts to the network`)
    if (!/già scaricato/.test(await page.locator('#status-step').textContent())) throw Error('No word that the game is already here')
    await page.evaluate(async name => (await caches.open('veil-game')).put(new URL(`kept/${name}.0`, location.href).href, new Response('spoilt')), packs[0])
    if (await read(packs[0]) !== first || asked !== 1) throw Error(`A spoilt part: ${asked} asked`)
    await page.unroute(`**/${packs[0]}.*`)
    // A browser that keeps nothing.
    const poor = await browser.newPage()
    await poor.addInitScript(() => Object.defineProperty(window, 'caches', { get() { return { open: async () => { throw new Error('denied') } } } }))
    await poor.route('**/index.js', route => route.fulfill({ contentType: 'text/javascript',
      body: 'class Engine { init() { return new Promise(() => {}) } preloadFile() { return new Promise(() => {}) } }' }))
    await poor.goto(process.argv[2])
    if (await read(packs[0], poor) !== first) throw Error('Without the shelf the game does not come')
    await poor.close()
    // A new version took the place of this one.
    await meet(`${packs[0]}.0`, Array(9).fill({ status: 404, body: '' }), async () => {
      const again = page.waitForEvent('load')
      read(packs[0]).catch(() => {})
      await again
      read(packs[0]).catch(() => {})
      await notice.waitFor({ state: 'visible', timeout: 20000 })
      if (!/versione nuova/.test(await notice.textContent())) throw Error('No word about the new version')
    })
    console.log('PASS parts')
  } finally { await browser.close() }
})().catch(e => { console.error(e); process.exit(1) })
