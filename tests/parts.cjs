// The packs of a staged site travel in parts, see PARTS in scripts/public_web.py.
// Each must come back whole, also when a part fails once and is asked again,
// and a part that stays missing or short must be refused with a notice.
// usage: node tests/parts.cjs http://127.0.0.1:PORT/
const { chromium } = require('playwright')
;(async () => {
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM || '/usr/bin/chromium' })
  try {
    const page = await browser.newPage()
    // Only the page is needed here: without the engine nothing else asks for a pack.
    await page.route('**/index.js', route => route.fulfill({ contentType: 'text/javascript',
      body: 'class Engine { static getMissingFeatures() { return [] } startGame() { return new Promise(() => {}) } }' }))
    await page.goto(process.argv[2])
    const packs = [...new Set((await page.content()).match(/veil-(phone-)?[0-9a-f]{16}\.pck/g))]
    if (packs.length !== 2) throw Error(`Expected two packs, found ${packs}`)
    const read = name => page.evaluate(async name => {
      try {
        const data = await (await fetch(name)).arrayBuffer()
        const sum = await crypto.subtle.digest('SHA-256', data)
        return [...new Uint8Array(sum)].map(b => b.toString(16).padStart(2, '0')).join('')
      } catch (e) { return `refused: ${e.message}` }
    }, name)
    for (const name of packs) {
      const sum = await read(name)
      if (!sum.startsWith(name.match(/[0-9a-f]{16}/)[0])) throw Error(`${name} came back different: ${sum}`)
      const whole = sum, half = await page.evaluate(async url => {
        const data = new Uint8Array(await (await fetch(url)).arrayBuffer())
        return btoa(String.fromCharCode(...data.subarray(0, 5000)))
      }, `${name}.1`)
      const answers = { missing: { status: 404, body: '' }, shortened: { status: 200, body: Buffer.from(half, 'base64') } }
      for (const [fault, answer] of Object.entries(answers)) {
        const url = `**/${name}.1`
        let left = 1
        const fail = route => left-- > 0 ? route.fulfill(answer) : route.continue()
        await page.route(url, fail)
        if (await read(name) !== whole) throw Error(`${name}: not repaired after a ${fault} part`)
        left = Infinity
        const got = await read(name)
        await page.unroute(url)
        if (!got.startsWith('refused')) throw Error(`${name}: a ${fault} part was accepted`)
        if (!await page.locator('#status-notice').isVisible()) throw Error(`${name}: no notice for a ${fault} part`)
        await page.evaluate(() => { document.getElementById('status-notice').style.display = 'none' })
      }
    }
    console.log('PASS parts')
  } finally { await browser.close() }
})().catch(e => { console.error(e); process.exit(1) })
