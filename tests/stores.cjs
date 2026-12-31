// The stores of a staged site (scripts/stores.py): the real engine receives each
// one, opened, and one touch of a bad network does not lose it.
// usage: node tests/stores.cjs http://127.0.0.1:PORT/
const { chromium } = require('playwright')
;(async () => {
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM || '/usr/bin/chromium', args: ['--enable-unsafe-swiftshader'] })
  try {
    const page = await browser.newPage({ viewport: { width: 480, height: 240 } })
    await page.addInitScript(() => { try { localStorage.setItem('veil-adult','1') } catch (e) {} })
    await page.goto(process.argv[2])
    await page.waitForFunction(() => window.veilStore, null, { timeout: 240000 })
    await page.waitForFunction(() => !document.getElementById('status'), null, { timeout: 240000 })
    const names = Object.keys(JSON.parse(require('node:fs').readFileSync(`${__dirname}/../stores.json`, 'utf8')))
    let failed = 0
    await page.route('**/*.pck.0', route => failed++ ? route.continue() : route.fulfill({ status: 503, body: '' }))
    for (const name of names) {
      const answer = await page.evaluate(name => new Promise(done => window.veilStore(name, `/tmp/check-${name}.pck`, (who, whole) => done(`${who} ${whole}`))), name)
      if (answer !== `${name} true`) throw Error(answer)
    }
    if (failed !== names.length+1) throw Error(`${failed} questions for ${names.length} stores`)
    console.log('PASS stores page')
  } finally { await browser.close() }
})().catch(e => { console.error(e); process.exit(1) })
