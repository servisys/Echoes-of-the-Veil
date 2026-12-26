// The page of the account against the true service, without the game and with
// pretended providers: CHROMIUM=… node accounts/page.test.cjs [folder for pictures]
const { chromium } = require('playwright')
const { createServer } = require('node:http')
const { readFileSync } = require('node:fs')
const { join } = require('node:path')
const assert = require('node:assert/strict')
;(async () => {
  const { listen, local, trial } = await import('./local.mjs')
  let html = ''
  const site = createServer((_, res) => res.setHeader('Content-Type', 'text/html; charset=utf-8').end(html))
  const home = await listen(site)
  const { env, world } = trial(`${home}/gioco/`, { google: '1081234', microsoft: 'AAAAsub', github: 583231 })
  const server = local(env)
  const service = await listen(server)
  html = '<!doctype html><meta name=viewport content="width=device-width"><canvas id=canvas tabindex=0></canvas>' +
    readFileSync(join(__dirname, 'page.html'), 'utf8').replace('SERVICE', service).replace('PROVIDERS', 'google microsoft github')
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM })
  try {
    // An iPhone 16 Pro Max on its side, inside Safari.
    const page = await browser.newPage({ viewport: { width: 932, height: 372 }, hasTouch: true })
    const errors = []
    page.on('pageerror', e => errors.push(e.message))
    let refuse = false
    // The true providers are never reached: the page where one chooses an
    // account is played here, where the service sends the browser to it.
    await page.route(`${service}/start/**`, async route => {
      const url = route.request().url(), door = (await fetch(url, { redirect: 'manual' })).headers.get('location'), q = new URL(door).searchParams
      const to = refuse ? `${q.get('redirect_uri')}?error=access_denied&state=${q.get('state')}` : world.door(door, /start\/(\w+)/.exec(url)[1])
      return route.fulfill({ contentType: 'text/html', body: `<script>location.replace(${JSON.stringify(to)})</script>` })
    })
    const shot = async name => {
      assert.ok(await page.evaluate(() => {
        const box = document.querySelector('#veil-account'), r = box.lastElementChild.getBoundingClientRect()
        return box.scrollWidth <= box.clientWidth && r.top >= 0 && r.bottom <= innerHeight
      }), name)
      if (process.argv[2]) await page.screenshot({ path: `${process.argv[2]}/${name}.png` })
    }
    const press = name => page.getByRole('button', { name, exact: true }).click()
    const title = value => page.getByRole('heading', { name: value, exact: true }).waitFor()
    const alert = value => page.locator('.bad', { hasText: value }).waitFor()
    const open = () => page.evaluate(() => { window.told = undefined; veilAccount.open(n => { window.told = n }) })
    const told = async value => { await page.waitForFunction(() => window.told !== undefined); assert.equal(await page.evaluate(() => window.told), value) }
    const inside = name => page.waitForFunction(n => window.veilAccount?.who() === n, name)
    await page.goto(`${home}/gioco/`)
    for (const [name, words] of [['google', 'Google'], ['microsoft', 'Microsoft'], ['github', 'GitHub']]) {
      await open()
      await title('Accedi')
      if (name === 'google') await shot('accedi')
      await press(words)
      await inside(name)
      // Back on the page of the game, with nothing left in its address.
      assert.equal(page.url(), `${home}/gioco/`)
      assert.equal(await page.evaluate(() => localStorage.getItem('veil-account-trip')), null)
      // The next visit finds the player still inside.
      await page.reload()
      await inside(name)
      await open()
      await page.getByText(`Sei entrato con ${words}.`).waitFor()
      if (name === 'google') await shot('account')
      if (name !== 'github') { await press('Esci'); await told('') }
    }
    assert.equal(env.DB.db.prepare('SELECT count(*) n FROM users').get().n, 3)
    assert.equal(env.DB.db.prepare('SELECT count(*) n FROM sessions').get().n, 1)
    await press('Elimina account')
    await shot('elimina')
    await press('Elimina per sempre')
    await told('')
    assert.equal(env.DB.db.prepare('SELECT count(*) n FROM users').get().n, 2)
    // Whoever changes their mind is told so.
    refuse = true
    await open()
    await press('Google')
    await alert('Accesso annullato')
    await shot('annullato')
    refuse = false
    // An address prepared by somebody else opens nothing here.
    const foreign = await fetch(`${service}/start/google?challenge=${'x'.repeat(43)}`, { redirect: 'manual' })
    const there = await fetch(world.door(foreign.headers.get('location'), 'google'), { redirect: 'manual' })
    await page.goto('about:blank')
    await page.goto(there.headers.get('location'))
    await page.waitForFunction(() => window.veilAccount && !location.hash)
    await page.waitForTimeout(300)
    assert.equal(await page.evaluate(() => veilAccount.who()), '')
    // A session closed elsewhere leads back to the entrance.
    await open()
    await press('Google')
    await inside('google')
    env.DB.db.exec('DELETE FROM sessions')
    await open()
    await alert('Accesso scaduto')
    await press('GitHub')
    await inside('github')
    // Without the service one is told so, and Escape leads back to the game.
    server.close(); server.closeAllConnections()
    await open()
    await alert('non risponde')
    await page.keyboard.press('Escape')
    await told('github')
    assert.deepEqual(errors, [])
    console.log('PASS account page')
  } finally { await browser.close(); site.close(); server.close() }
})().catch(e => { console.error(e); process.exit(1) })
