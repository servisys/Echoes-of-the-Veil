// The entrance and the page of the account against the true service, with a
// pretended Entra and a pretended game:
//   npm ci --prefix accounts && node accounts/page.test.cjs [folder for pictures]
const { chromium } = require('playwright')
const { createHash } = require('node:crypto')
const { execFileSync } = require('node:child_process')
const { existsSync, readFileSync, mkdtempSync, mkdirSync, writeFileSync } = require('node:fs')
const { tmpdir } = require('node:os')
const { join } = require('node:path')
const assert = require('node:assert/strict')
const PEOPLE = {
  google: { oid: 'aaaaaaaa-0000-4000-8000-000000000001', email: 'oda@example.org', idp: 'google.com' },
  code: { oid: 'aaaaaaaa-0000-4000-8000-000000000002', email: 'oda@example.org' },
  apple: { oid: 'aaaaaaaa-0000-4000-8000-000000000003', email: 'x7k2@privaterelay.appleid.com', idp: 'https://appleid.apple.com' }
}
const hero = name => JSON.stringify({ game: 'echoes-of-the-veil', version: 1, data: { who: { name: `s:${name}` } } })
;(async () => {
  const { database, trial, serve, listen, HOST, OFFICE, FIRM } = await import('./local.mjs')
  const folder = mkdtempSync(join(tmpdir(), 'veil-'))
  // The true page, as scripts/public_web.py prepares it, beside a small game.
  // Of two versions of an app the newer is offered, and nothing else is told.
  const apps = mkdtempSync(join(tmpdir(), 'veil-apps-'))
  for (const name of ['0.1.9.2-windows.exe', '0.1.10.1-windows.exe', '0.1.10.1-windows.zip', '0.1.10.1-android.apk']) writeFileSync(join(apps, `Echoes-of-the-Veil-${name}`), Buffer.alloc(2e6))
  // The signed words, as scripts/pieces.py leaves them at the end of its file.
  for (const tipo of ['windows', 'android']) {
    const words = Buffer.from(JSON.stringify({ testo: JSON.stringify({ tipo, versione: '0.1.10.1', installatore: { sha256: createHash('sha256').update(Buffer.alloc(2e6)).digest('hex') }, pezzi: { nome: `Echoes-of-the-Veil-0.1.10.1-${tipo}.pezzi` } }), firma: 'x' })), end = Buffer.alloc(8, 'VEILVEIL')
    end.writeUInt32LE(words.length)
    writeFileSync(join(apps, `Echoes-of-the-Veil-0.1.10.1-${tipo}.pezzi`), Buffer.concat([words, end]))
  }
  mkdirSync(join(apps, 'chiave-di-prova'))
  const build = more => execFileSync('python3', [join(__dirname, 'page.test.py'), folder], { stdio: 'pipe', env: { VEIL_APPS: apps, VEIL_APPS_AT: 'https://files.example.test/app', ...process.env, VEIL_ACCOUNT: 'required', VEIL_ENTRA: HOST, VEIL_WORK: '1', ...more } })
  // Only a trial goes without the privacy notice, and that needs both words.
  assert.throws(() => build({ VEIL_OWNER: 'Prova S.r.l.', VEIL_CONTACT: '' }), /privacy notice/)
  build({ VEIL_TRIAL: '1', VEIL_OWNER: '' })
  assert.ok(!existsSync(join(folder, 'privacy')))
  // Only the page of the trial calls its apps a trial.
  const entrance = () => readFileSync(join(folder, 'accesso/index.html'), 'utf8')
  assert.match(entrance(), /Versione di prova 0\.1\.10\.1\./)
  build({})
  assert.match(entrance(), /<p>Versione 0\.1\.10\.1\./)
  assert.doesNotMatch(entrance(), /Versione di prova/)
  assert.match(readFileSync(join(folder, 'privacy/index.html'), 'utf8'), /Layer3 S\.r\.l\., Viale Grado 54, 33050 Pavia di Udine \(UD\)<[^]*mailto:info@layertre\.it/)
  build({ VEIL_OWNER: 'Prova & Figli S.r.l.', VEIL_CONTACT: 'privacy@example.org' })
  assert.ok(!existsSync(join(folder, 'accesso/privacy.html')))
  const db = await database()
  PEOPLE.clerk = { oid: 'bbbbbbbb-0000-4000-8000-000000000001', email: 'ada@firm.example', firm: FIRM }
  const { world, env } = trial('', PEOPLE, db)
  const server = serve(folder, env)
  env.SITE = `http://localhost:${await listen(server)}`
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM })
  const seen = []
  try {
    let who = 'google', wanted
    async function visitor(viewport = { width: 932, height: 372 }) {
      const context = await browser.newContext({ viewport, hasTouch: true, deviceScaleFactor: process.argv[2] ? 2 : 1 })
      const page = await context.newPage(), errors = []
      page.on('pageerror', e => errors.push(e.message))
      page.on('console', m => seen.push(m.text()))
      page.on('framenavigated', f => seen.push(f.url().slice(0, 160)))
      context.setDefaultTimeout(10000)
      await context.route(url => [HOST, OFFICE].includes(url.origin), async route => {
        const request = route.request()
        if (world.down) return route.abort()
        const headers = { 'Access-Control-Allow-Origin': env.SITE }
        const { to, status = 200, json } = await world.page(request.url(), request.postData(), q => { wanted = q; return who })
        return to ? route.fulfill({ contentType: 'text/html', body: `<script>location.replace(${JSON.stringify(to)})</script>` }) : route.fulfill({ status, headers, json })
      })
      const press = name => page.getByRole('button', { name, exact: true }).click()
      // Through the choice of the way, as whoever comes next.
      const go = async name => { await press(name); await press({ code: 'Codice via email', apple: 'Apple', clerk: 'Microsoft aziendale', microsoft: 'Microsoft personale' }[who] || 'Google') }
      const title = name => page.getByRole('heading', { name, exact: true }).waitFor()
      const alert = text => page.locator('.bad', { hasText: text }).waitFor()
      const inGame = async () => { await page.waitForURL(`${env.SITE}/`); await page.getByText('gioco di').waitFor(); return page.evaluate(() => veilAccount.who()) }
      const shot = async name => { if (process.argv[2]) { await page.waitForTimeout(250); await page.screenshot({ path: `${process.argv[2]}/${name}.png` }) } }
      const adult = async () => { await page.goto(env.SITE); await page.waitForURL('**/accesso/'); await press('Ho almeno 18 anni') }
      const post = (act, body) => page.evaluate(([a, b]) => fetch(`/api/${a}`, { method: 'POST', headers: { 'Content-Type': 'application/json', 'X-Veil': '1' }, body: JSON.stringify(b) }).then(r => r.json()), [act, body])
      return { context, page, errors, press, go, title, alert, inGame, shot, adult, post }
    }
    const a = await visitor()
    // Without an account: only the entrance, both doors at once on a phone.
    await a.adult()
    for (const name of ['ENTRA', 'CREA ACCOUNT']) {
      const box = await a.page.getByRole('button', { name, exact: true }).boundingBox()
      assert.ok(box.y > 0 && box.y + box.height < 372 && box.height >= 44, name)
    }
    assert.ok(await a.page.evaluate(() => document.documentElement.scrollWidth <= innerWidth))
    assert.equal(await a.page.getByRole('button', { name: 'Gioca senza account' }).count(), 0)
    await a.shot('ingresso')
    await a.press('ENTRA')
    await a.page.locator('#panel').getByRole('link', { name: 'informativa sulla privacy' }).click()
    await a.title('Chi risponde dei dati')
    const notice = await a.page.locator('main').innerText()
    assert.match(notice, /Prova & Figli S\.r\.l\./)
    assert.doesNotMatch(notice, /OWNER|CONTACT|DATE/)
    assert.ok(await a.page.evaluate(() => document.documentElement.scrollWidth <= innerWidth))
    if (process.argv[2]) await a.page.screenshot({ path: `${process.argv[2]}/privacy.png`, fullPage: true })
    await a.page.getByRole('link', { name: 'Torna all’ingresso' }).click()
    await a.page.getByRole('button', { name: 'ENTRA', exact: true }).waitFor()
    // The game for each device: two files, two ways without one.
    assert.deepEqual(await a.page.locator('.place .get').evaluateAll(all => all.map(l => [l.textContent, l.href])),
      ['Windows windows.exe', 'Android android.apk'].map(one => one.split(' ')).map(([name, file]) => [`Scarica per ${name} • 2 MB`, `https://files.example.test/app/Echoes-of-the-Veil-0.1.10.1-${file}`]))
    assert.deepEqual(await a.page.locator('.go a').allTextContents(), ['Windows', 'Android', 'iPhone e iPad', 'Mac'])
    assert.ok(!(await a.page.content()).includes('chiave'))
    await a.page.getByRole('link', { name: 'Windows', exact: true }).click()
    await a.page.waitForFunction(() => { const b = document.querySelector('#windows').getBoundingClientRect(); return b.top >= 0 && b.top < innerHeight })
    await a.shot('scarica')
    assert.ok(await a.page.evaluate(() => document.documentElement.scrollWidth <= innerWidth))

    await a.go('ENTRA')
    const player = await a.inGame()
    assert.match(player, /^[0-9a-f-]{36}$/)
    assert.deepEqual([wanted.prompt, wanted.scope.split(' ').slice(0, 3).join(' '), wanted.response_type, wanted.code_challenge_method], ['login', 'openid profile email', 'code', 'S256'])
    assert.equal(wanted.domain_hint, 'Google')
    // Nothing of Entra stays in the browser, and no script reads the session.
    assert.deepEqual(await a.page.evaluate(() => [sessionStorage.length, Object.keys(localStorage).sort().join(), document.cookie]), [0, 'veil-adult,veil-player', ''])
    // The next visit goes straight in, even if Entra is away.
    world.down = true
    await a.page.goto(env.SITE)
    assert.equal(await a.inGame(), player)
    world.down = false

    // The same address from another way: refused, and the person reads why.
    const b = await visitor({ width: 390, height: 780 })
    await b.adult()
    await b.shot('ingresso-verticale')
    if (process.argv[2]) await b.page.screenshot({ path: `${process.argv[2]}/verticale-intera.png`, fullPage: true })
    who = 'code'
    await b.go('CREA ACCOUNT')
    await b.alert('Questa email è già usata da un altro accesso')
    assert.deepEqual([wanted.prompt, wanted.domain_hint], ['create', undefined])
    await b.shot('email-usata')
    who = 'google'
    await b.go('ENTRA')
    assert.equal(await b.inGame(), player)

    // An app asks to enter: b, who is out, enters first and then compares the code.
    const { createHash, randomBytes } = require('node:crypto')
    const app = act => fetch(`${env.SITE}/auth/app/${act}`, { method: 'POST', headers: { 'X-Veil': 'app', 'Content-Type': 'application/json', Authorization: `Bearer ${app.secret}` }, body: JSON.stringify({ app: 'windows', key: createHash('sha256').update(app.secret).digest('base64url') }) }).then(r => r.json())
    app.secret = randomBytes(32).toString('base64url')
    const d = await visitor()
    let asked = await app('ask')
    await d.page.goto(asked.page)
    if (await d.page.getByRole('button', { name: 'Ho almeno 18 anni' }).count()) await d.press('Ho almeno 18 anni')
    // Nothing but the step that is left, all of it on a low screen.
    await d.title('Manca un passo per far entrare l’app')
    assert.equal(await d.page.locator('.code').textContent(), `${asked.code.slice(0, 4)}-${asked.code.slice(4)}`)
    assert.equal(await d.page.getByRole('button', { name: 'ENTRA', exact: true }).count(), 0)
    assert.ok(!await d.page.locator('#scarica').isVisible() && !await d.page.locator('#tale').isVisible())
    const only = await d.page.getByRole('button', { name: 'ENTRA E CONFERMA' }).boundingBox()
    assert.ok(only.y > 0 && only.y + only.height < 372)
    await d.shot('app-entra')
    await d.go('ENTRA E CONFERMA')
    await d.title('Fai entrare l’app per Windows?')
    assert.equal(await d.page.locator('.code').textContent(), `${asked.code.slice(0, 4)}-${asked.code.slice(4)}`)
    assert.ok(!d.page.url().includes(asked.code))
    for (const name of ['SÌ, È LO STESSO', 'No']) assert.ok(await d.page.getByRole('button', { name, exact: true }).isVisible(), name)
    await d.shot('app-conferma')
    assert.equal((await app('ready')).result, 'wait')
    await d.press('No')
    await d.alert('non è stata collegata')
    assert.equal((await app('ready')).error, 'session')
    asked = await app('ask')
    await d.page.goto('about:blank')
    await d.page.goto(asked.page)
    await d.press('SÌ, È LO STESSO')
    await d.alert('App collegata')
    assert.deepEqual(await app('ready'), { result: 'in', player, email: 'oda@example.org' })
    await d.shot('app-collegata')
    // The code written by hand, when the link did not bring it.
    app.secret = randomBytes(32).toString('base64url')
    const written = (await app('ask')).code
    await d.press('Collega un’app')
    await d.page.getByLabel('scrivi qui il codice').fill('abc')
    await d.press('CONTINUA')
    await d.alert('otto lettere')
    await d.shot('app-codice')
    await d.page.getByLabel('scrivi qui il codice').fill(` ${written.slice(0, 4).toLowerCase()} - ${written.slice(4)}`)
    await d.page.keyboard.press('Enter')
    await d.press('SÌ, È LO STESSO')
    await d.alert('App collegata')
    assert.deepEqual(await app('ready'), { result: 'in', player, email: 'oda@example.org' })
    // The same link again, and closing the app from here.
    await d.page.goto('about:blank')
    await d.page.goto(asked.page)
    await d.alert('non vale più')
    await d.page.getByRole('button', { name: 'Scollega' }).first().click()
    await d.alert('App scollegata')
    assert.equal((await app('ready')).error, 'session')
    await d.press('GIOCA')
    assert.equal(await d.inGame(), player)

    // The browser is in one account and the app is wanted in another: the same
    // code goes on with whoever comes in.
    const e = await visitor()
    await e.adult()
    await e.go('ENTRA')
    assert.equal(await e.inGame(), player)
    app.secret = randomBytes(32).toString('base64url')
    asked = await app('ask')
    await e.page.goto(asked.page)
    await e.page.getByText('L’app userà l’account oda@example.org.').waitFor()
    who = 'apple'
    await e.press('Usa un altro account')
    await e.press('Apple')
    await e.page.getByText('L’app userà l’account x7k2@privaterelay.appleid.com.').waitFor()
    assert.deepEqual([wanted.prompt, wanted.domain_hint], ['login', 'apple'])
    assert.equal(await e.page.locator('.code').textContent(), `${asked.code.slice(0, 4)}-${asked.code.slice(4)}`)
    assert.equal((await app('ready')).result, 'wait')
    await e.press('SÌ, È LO STESSO')
    await e.alert('App collegata')
    const other = await app('ready')
    assert.deepEqual([other.result, other.email, other.player === player], ['in', PEOPLE.apple.email, false])
    who = 'google'

    // One plays from one place: d began, then b does, and d reads why it is out.
    const start = { push: [], drop: [], hold: [], aside: [], start: true }
    assert.equal((await d.post('sync', start)).player, player)
    assert.equal((await b.post('sync', start)).player, player)
    assert.equal((await d.post('sync', start)).error, 'moved')
    await d.page.goto(`${env.SITE}/accesso/?altrove`)
    await d.alert('da un altro dispositivo')
    await d.page.getByRole('button', { name: 'ENTRA', exact: true }).waitFor()
    await d.shot('altrove')

    // Leaving: this game only, then all of them.
    // From the menu of the game the question comes at once, and nothing else.
    await b.page.goto(`${env.SITE}/accesso/?esci`)
    await b.page.getByRole('button', { name: 'Torna al gioco' }).waitFor()
    assert.equal(b.page.url(), `${env.SITE}/accesso/`)
    assert.equal(await b.page.evaluate(() => fetch('/api/me', { method: 'POST', headers: { 'Content-Type': 'application/json', 'X-Veil': '1' }, body: '{}' }).then(r => r.status)), 200)
    await b.press('Esci da Echoes of the Veil')
    await b.alert('Sei uscito')
    await b.page.goto(env.SITE)
    await b.page.waitForURL('**/accesso/')

    // Two accounts with characters: a person chooses.
    who = 'apple'
    await b.go('ENTRA')
    assert.notEqual(await b.inGame(), player)
    const push = (n, name) => ({ push: [{ id: String(n).padStart(32, '0'), base: 0, data: hero(name), note: 'Livello 5 • Ranger' }], drop: [], hold: [], aside: [], start: true })
    await b.post('sync', push(1, 'Mela'))
    await a.post('sync', push(2, 'Oda'))
    env.now = () => Date.now() + 20 * 60e3
    world.now = env.now
    await a.page.goto(`${env.SITE}/accesso/`)
    await a.shot('account')
    await a.press('Collega un altro accesso')
    who = 'google'
    await a.press('CONFERMA CHI SONO')
    await a.page.getByRole('button', { name: 'ENTRA CON L’ALTRO' }).waitFor()
    assert.equal(wanted.prompt, 'login')
    who = 'apple'
    await a.go('ENTRA CON L’ALTRO')
    await a.title('Quali personaggi tieni?')
    await a.shot('scelta')
    await a.page.getByRole('button', { name: 'Tieni questi' }).first().click()
    await a.alert('Account uniti')
    await a.shot('messi-da-parte')
    await a.press('Riprendi')
    await a.alert('Mela è di nuovo')

    // Whoever changes their mind, and an Entra that does not answer.
    who = null
    const c = await visitor()
    await c.adult()
    await c.go('ENTRA')
    await c.alert('Accesso annullato')
    world.down = true
    await c.go('ENTRA')
    await c.alert('Layer3 Giochi in questo momento non risponde')
    await c.shot('non-risponde')
    world.down = false
    // An address made by somebody else opens nothing.
    await c.page.goto('about:blank')
    await c.page.goto(`${env.SITE}/accesso/#code=rubato&state=x`)
    await c.alert('non viene da un accesso cominciato qui')
    who = 'google'
    await c.go('ENTRA')
    assert.equal(await c.inGame(), player)

    // The account of a company, and then a proof of who one is by the same door.
    who = 'clerk'
    const f = await visitor()
    await f.adult()
    await f.press('ENTRA')
    await f.shot('modi')
    await f.press('Indietro')
    await f.go('ENTRA')
    const clerk = await f.inGame()
    assert.notEqual(clerk, player)
    assert.equal(wanted.prompt, 'select_account')
    await f.page.goto(`${env.SITE}/accesso/`)
    await f.page.getByText('Account aziendale Microsoft').waitFor()
    await f.page.getByText('ada@firm.example').waitFor()
    await f.shot('azienda')
    env.now = world.now = () => Date.now() + 60 * 60e3
    await f.page.reload()
    await f.press('Collega un altro accesso')
    assert.equal(await f.page.getByRole('button', { name: 'CONFERMA CHI SONO', exact: true }).count(), 0)
    await f.press('CONFERMA CON L’ACCOUNT AZIENDALE')
    await f.page.getByRole('button', { name: 'ENTRA CON L’ALTRO' }).waitFor()
    await f.press('ENTRA CON L’ALTRO')
    // Who says no there may need the administrator of the company.
    who = null
    await f.press('Microsoft aziendale')
    await f.alert('approvazione del suo amministratore')
    who = 'google'

    // The copies on this device: they stay while something has not been sent,
    // and go away with the session otherwise.
    const files = (page, act) => page.evaluate(([p, write]) => new Promise(done => {
      const ask = indexedDB.open('/userfs', 21)
      ask.onupgradeneeded = () => ask.result.createObjectStore('FILE_DATA')
      ask.onsuccess = () => {
        const t = ask.result.transaction('FILE_DATA', 'readwrite'), s = t.objectStore('FILE_DATA'), keys = s.getAllKeys()
        if (write) for (const id of [p, 'altro']) s.put({}, `/userfs/godot/app_userdata/x/players/${id}/0.json`)
        t.oncomplete = () => { ask.result.close(); done(keys.result.length) }
      }
    }), [player, act])
    await files(a.page, true)
    await a.page.evaluate(() => veilAccount?.unsaved(true)).catch(() => a.page.evaluate(() => localStorage.setItem('veil-unsaved', '1')))
    await a.page.goto(`${env.SITE}/accesso/`)
    await a.press('Esci dall’account')
    await a.alert('non ancora arrivati')
    await a.press('Esci da tutti i giochi')
    await a.page.getByRole('button', { name: 'CREA ACCOUNT' }).waitFor()
    assert.equal(await files(a.page), 2)
    await a.go('ENTRA')
    await a.inGame()
    await a.page.evaluate(() => veilAccount.unsaved(false))
    await a.page.goto(`${env.SITE}/accesso/`)
    await a.press('Esci dall’account')
    await a.press('Esci da Echoes of the Veil')
    await a.alert('Sei uscito')
    assert.equal(await files(a.page), 1)

    // Deleting asks for a proof first.
    env.now = world.now = () => Date.now() + 40 * 60e3
    await c.page.goto(`${env.SITE}/accesso/`)
    await c.press('Cancella il mio account')
    await c.press('CONFERMA CHI SONO')
    await c.title('Cancella il mio account')
    await c.shot('cancella')
    await c.press('Cancella per sempre')
    await c.alert('Account cancellato')
    // Only the clerk is left.
    assert.deepEqual((await db.q`SELECT id FROM utenti`).map(u => u.id), [clerk])
    for (const v of [a, b, c, d, e, f]) assert.deepEqual(v.errors, [])
    console.log('PASS page')
  } catch (e) {
    console.error(seen.slice(-12).join('\n'))
    throw e
  } finally {
    await browser.close()
    server.close()
    server.closeAllConnections()
    await db.close()
  }
})().catch(e => { console.error(e); process.exit(1) })
