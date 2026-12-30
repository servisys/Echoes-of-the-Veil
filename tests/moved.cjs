// The sign left at the old address: who has nothing there goes on at once, who
// has characters may take them along, as files that the game imports.
//   node tests/moved.cjs [folder for a picture]
const { chromium } = require('playwright')
const assert = require('node:assert/strict')
const { execFileSync } = require('node:child_process')
const { mkdtempSync, readFileSync, writeFileSync } = require('node:fs')
const { createServer } = require('node:http')
const { tmpdir } = require('node:os')
const { join } = require('node:path')
;(async () => {
  const site = mkdtempSync(join(tmpdir(), 'moved-')), NEW = 'https://new.example.test/'
  writeFileSync(join(site, 'index.html'), '<p>the old game</p>')
  const sign = () => execFileSync('python3', [join(__dirname, '../scripts/moved.py'), site, NEW])
  sign(); sign()
  assert.equal(readFileSync(join(site, 'gioco.html'), 'utf8'), '<p>the old game</p>')
  const server = createServer((ask, reply) => {
    const file = { '/': 'index.html', '/gioco.html': 'gioco.html' }[ask.url]
    reply.writeHead(file ? 200 : 404, { 'Content-Type': 'text/html; charset=utf-8' }).end(file ? readFileSync(join(site, file)) : '')
  })
  await new Promise(done => server.listen(0, '127.0.0.1', done))
  const HERE = `http://127.0.0.1:${server.address().port}/`
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM })
  const hero = readFileSync(join(__dirname, 'account.hero.json'), 'utf8')
  // Opens the old address in a browser that keeps these files of the game.
  const visit = async files => {
    const context = await browser.newContext({ viewport: { width: 390, height: 844 } }), page = await context.newPage()
    await context.route(`${NEW}**`, route => route.fulfill({ contentType: 'text/html', body: 'new' }))
    if (files) {
      await page.goto(`${HERE}gioco.html`)
      await page.evaluate(files => new Promise((done, fail) => {
        const ask = indexedDB.open('/userfs', 21)
        ask.onupgradeneeded = () => ask.result.createObjectStore('FILE_DATA')
        ask.onerror = fail
        ask.onsuccess = () => {
          const work = ask.result.transaction('FILE_DATA', 'readwrite')
          for (const [path, text] of Object.entries(files)) work.objectStore('FILE_DATA').put({ timestamp: new Date(), mode: 33206, contents: new TextEncoder().encode(text) }, path)
          work.oncomplete = () => { ask.result.close(); done() }
        }
      }), files)
    }
    await page.goto(HERE).catch(() => {})
    return page
  }
  try {
    let page = await visit()
    await page.waitForURL(NEW)
    page = await visit({ '/userfs/audio.cfg': 'x' })
    await page.waitForURL(NEW)
    page = await visit({ '/userfs/heroes/0.json': hero, '/userfs/heroes/3.json': 'broken', '/userfs/heroes/0.json.tmp': hero, '/userfs/bell.cfg': 'x', '/userfs/heroes/adopted': '' })
    assert.equal(await page.getByRole('button', { name: 'Scarica' }).count(), 2)
    assert.match(await page.locator('li').nth(1).innerText(), /Senza nome/)
    assert.equal(await page.getByText('versione molto vecchia').count(), 0)
    if (process.argv[2]) await page.screenshot({ path: join(process.argv[2], 'trasloco.png') })
    const [file] = await Promise.all([page.waitForEvent('download'), page.getByRole('button', { name: 'Scarica' }).first().click()])
    assert.match(file.suggestedFilename(), /^echoes-.+\.json$/)
    assert.equal(readFileSync(await file.path(), 'utf8'), hero)
    assert.equal(page.url(), HERE)
    await page.getByRole('link', { name: 'VAI AL NUOVO INDIRIZZO' }).click()
    await page.waitForURL(NEW)
    page = await visit({ '/userfs/bell.cfg': 'x' })
    await page.getByText('versione molto vecchia').waitFor()
    await page.getByRole('link', { name: 'Apri il gioco vecchio' }).click()
    await page.getByText('the old game').waitFor()
    console.log('PASS moved')
  } finally { await browser.close(); server.close() }
})().catch(e => { console.error(e); process.exit(1) })
