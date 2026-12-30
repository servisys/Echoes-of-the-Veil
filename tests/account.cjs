// The whole way in, with the exported game: entrance, a pretended Entra, the
// characters of the account in the game, and a visit without the service.
//   node tests/account.cjs <site made with VEIL_ACCOUNT=required and VEIL_ENTRA=https://veil-pretended.ciamlogin.com> [picture]
const { chromium } = require('playwright')
const assert = require('node:assert/strict')
const { readFileSync } = require('node:fs')
;(async () => {
  const { HOST, database, listen, serve, trial } = await import('../accounts/local.mjs')
  const db = await database(), { env, world } = trial('', { oda: { oid: 'aaaaaaaa-0000-4000-8000-000000000001', email: 'oda@example.org', idp: 'google.com' } }, db)
  let away = false, asked = 0
  env.cut = () => { asked++; return away }
  const server = serve(process.argv[2], env)
  env.SITE = `http://localhost:${await listen(server)}`
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM, args: ['--enable-unsafe-swiftshader'] })
  const errors = []
  try {
    const context = await browser.newContext({ viewport: { width: 932, height: 430 }, hasTouch: true })
    await context.addInitScript(() => localStorage.setItem('veil-adult', '1'))
    await context.route(`${HOST}/**`, async route => {
      const { to, status = 200, json } = await world.page(route.request().url(), route.request().postData(), () => 'oda')
      return to ? route.fulfill({ contentType: 'text/html', body: `<script>location.replace(${JSON.stringify(to)})</script>` })
        : route.fulfill({ status, headers: { 'Access-Control-Allow-Origin': env.SITE }, json })
    })
    const page = await context.newPage()
    page.on('pageerror', e => errors.push(e.message))
    page.on('console', m => { if (m.type() === 'error') errors.push(m.text()) })
    const until = async (what, check, seconds = 150) => {
      for (let i = 0; i < seconds * 2; i++) { if (await check()) return; await page.waitForTimeout(500) }
      throw Error(`Never: ${what}\n${errors.join('\n')}`)
    }
    // What the game wrote in the browser for this player.
    const files = () => page.evaluate(() => new Promise(done => {
      const ask = indexedDB.open('/userfs')
      ask.onupgradeneeded = () => { ask.transaction.abort(); done([]) }
      ask.onsuccess = () => {
        if (!ask.result.objectStoreNames.contains('FILE_DATA')) { ask.result.close(); return done([]) }
        const keys = ask.result.transaction('FILE_DATA').objectStore('FILE_DATA').getAllKeys()
        keys.onsuccess = () => { ask.result.close(); done(keys.result.filter(k => k.includes(`/players/${localStorage.getItem('veil-player')}/`)).map(k => k.split('/').pop())) }
      }
    }))
    await page.goto(env.SITE)
    await page.getByRole('button', { name: 'ENTRA', exact: true }).click()
    await page.getByRole('button', { name: 'Google', exact: true }).click()
    await page.waitForURL(`${env.SITE}/`)
    const player = await page.evaluate(() => veilAccount.who())
    // A character that this player made on another device.
    await db.q`INSERT INTO personaggi (utente, id, versione, nome, cenno, dati, aggiornato) VALUES (${player}, ${'a'.repeat(32)}, 3, 'Oda', '', ${readFileSync(`${__dirname}/account.hero.json`, 'utf8')}, 1)`
    await until('the character arrives in the game', async () => (await files()).includes('0.json'))
    assert.ok(asked > 2)
    await page.waitForTimeout(3000)
    if (process.argv[3]) await page.screenshot({ path: process.argv[3], timeout: 90000 })
    assert.deepEqual(errors, [])
    // The service is away: the game opens all the same, with the character.
    away = true
    const before = asked
    await page.reload()
    await until('the game asks for the account again', async () => asked > before)
    assert.equal(page.url(), `${env.SITE}/`)
    assert.ok((await files()).includes('0.json'))
    away = false
    await until('it finds the account by itself', async () => asked > before + 1, 60)
    // The same person began on another device: the game closes and says why.
    // Then they come back here. An open game asks by itself every minute, but
    // here a frame lasts seconds and the clock of the game crawls: cloud.gd
    // looks at that.
    await db.q`UPDATE sessioni SET gioca = 2`
    await page.reload()
    await page.waitForURL('**/accesso/**', { timeout: 150000 })
    await page.locator('.bad', { hasText: 'da un altro dispositivo' }).waitFor()
    await page.getByRole('button', { name: 'ENTRA', exact: true }).click()
    await page.getByRole('button', { name: 'Google', exact: true }).click()
    await page.waitForURL(`${env.SITE}/`)
    const seen = asked
    await until('the game begins here again', async () => asked > seen && (await files()).includes('0.json'))
    assert.equal((await db.q`SELECT gioca FROM sessioni WHERE gioca = 1`).length, 1)
    // The session is closed from elsewhere: back to the entrance.
    await db.q`DELETE FROM sessioni`
    await page.reload()
    await page.waitForURL('**/accesso/**', { timeout: 150000 })
    await page.getByRole('button', { name: 'CREA ACCOUNT' }).waitFor()
    // Nothing was waiting to be sent, so nothing stays on the device.
    assert.deepEqual(await files(), [])
    console.log('PASS account')
  } finally {
    await browser.close()
    server.close()
    server.closeAllConnections()
    await db.close()
  }
})().catch(e => { console.error(e); process.exit(1) })
