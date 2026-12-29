// An old page kept by the browser takes the new one by itself, and never goes
// round: node tests/renew.cjs <site made by public_web.py>
const { chromium } = require('playwright')
const assert = require('node:assert/strict')
const { createServer } = require('node:http')
const { readFileSync } = require('node:fs')
const { join } = require('node:path')
;(async () => {
  const html = readFileSync(join(process.argv[2], 'index.html'), 'utf8'), now = JSON.parse(readFileSync(join(process.argv[2], 'versione.json'), 'utf8'))
  const script = html.match(/<script>(?:(?!<\/script>)[^])*versione\.json[^]*?<\/script>/)[0]
  assert.ok(script.includes(`'${now.pagina}'`))
  const page_ = id => `<!DOCTYPE html><title>${id}</title>${script.replace(now.pagina, id)}<script src="index.js"></script>`
  const OLD = 'a'.repeat(16), NEW = 'b'.repeat(16)
  let online = OLD, told = OLD, count = 0, away = false
  const server = createServer((req, res) => {
    const path = req.url.split('?')[0]
    if (path === '/versione.json') return away ? req.destroy() : res.end(JSON.stringify({ pagina: told }))
    // As badly as possible: kept for a day without asking.
    res.setHeader('Cache-Control', 'max-age=86400')
    if (path === '/index.js') { res.setHeader('Content-Type', 'text/javascript'); return res.end(`window.engine='${online}'`) }
    if (path !== '/') return res.writeHead(404).end()
    count++
    res.setHeader('Content-Type', 'text/html')
    res.end(page_(online))
  })
  await new Promise(done => server.listen(0, '127.0.0.1', done))
  const url = `http://127.0.0.1:${server.address().port}/?prova=nevi#x`
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM })
  try {
    const context = await browser.newContext()
    const open = async () => { const page = await context.newPage(); await page.goto(url); await page.waitForTimeout(1200); return page }
    const state = page => page.evaluate(() => [document.title, window.engine, location.search])
    assert.deepEqual(await state(await open()), [OLD, OLD, '?prova=nevi'])
    assert.equal(count, 1)
    // The browser keeps the old one, the site has gone on.
    online = told = NEW
    away = true
    assert.deepEqual(await state(await open()), [OLD, OLD, '?prova=nevi'])
    assert.equal(count, 1)
    away = false
    assert.deepEqual(await state(await open()), [NEW, NEW, '?prova=nevi'])
    // The version is told, the page is not there yet: once, then one plays.
    const before = count
    told = 'c'.repeat(16)
    assert.deepEqual(await state(await open()), [NEW, NEW, '?prova=nevi'])
    assert.ok(count - before <= 2, `${count - before}`)
    console.log('PASS renew page')
  } finally { await browser.close(); server.close() }
})().catch(e => { console.error(e); process.exit(1) })
