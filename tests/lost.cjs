// The graphics are taken away from the page in the middle of the game: it must
// save, open again by itself without the alert of the engine and go back to the
// same character without passing by the list; soon after, a second loss must
// wait for a touch. usage: node tests/lost.cjs http://127.0.0.1:PORT/
const { chromium } = require('playwright')
const HERO = {game:'echoes-of-the-veil',version:1,data:{who:{name:'s:Prova'},hero:{stage:'i:3',health:'i:77'}}}
;(async () => {
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM || '/usr/bin/chromium', args: ['--enable-unsafe-swiftshader'] })
  try {
    const page = await browser.newPage({viewport:{width:480,height:240},hasTouch:true,
      userAgent:'Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1'})
    const alerts = []
    page.on('dialog', d => { alerts.push(d.message()); d.dismiss() })
    page.on('pageerror', e => console.log('page error', e.message))
    await page.addInitScript(() => { try { localStorage.setItem('veil-adult','1') } catch (e) {} })
    const address = process.argv[2]
    // The store of the browser, as the engine keeps it.
    const store = (mode,job,value) => page.evaluate(async ([mode,job,value]) => {
      const base = await new Promise((yes,no) => {
        const ask = indexedDB.open('/userfs',21)
        ask.onupgradeneeded = () => ask.result.createObjectStore('FILE_DATA').createIndex('timestamp','timestamp',{unique:false})
        ask.onsuccess = () => yes(ask.result); ask.onerror = no
      })
      const files = base.transaction('FILE_DATA',mode).objectStore('FILE_DATA')
      const wait = ask => new Promise((yes,no) => { ask.onsuccess = () => yes(ask.result); ask.onerror = no })
      let answer = null
      if (job==='write') {
        let path = '/userfs'
        for (const part of ['godot','app_userdata','Echoes of the Veil','heroes'])
          await wait(files.put({timestamp:new Date(),mode:16895},path += '/'+part))
        await wait(files.put({timestamp:new Date(),mode:33206,contents:new TextEncoder().encode(value)},path+'/0.json'))
      } else {
        const keys = await wait(files.getAllKeys())
        const key = keys.find(k => k.endsWith('heroes/0.json'))
        answer = {keys, text: key ? new TextDecoder().decode((await wait(files.get(key))).contents) : ''}
      }
      base.close()
      return answer
    },[mode,job,value])
    await page.goto(new URL('Godot-LICENSE.txt',address).href)
    await store('readwrite','write',JSON.stringify(HERO))
    await page.goto(address)
    // What the network gives after the loss: the game must already be here.
    let heavy = []
    page.on('request', r => { if (/\.pck\.|\.wasm/.test(r.url())) heavy.push(r.url().split('/').pop()) })
    const ready = () => page.waitForFunction(() => !document.getElementById('status') && window.veilLost?.save, null, {timeout:240000})
    const lose = () => page.evaluate(() => document.getElementById('canvas').getContext('webgl2').getExtension('WEBGL_lose_context').loseContext())
    await ready()
    if (await page.evaluate(() => veilLost.back)) throw Error('A first visit counts as a return')
    await page.evaluate(() => { window.before = true })
    heavy = []
    await lose()
    await page.waitForSelector('#veil-lost',{timeout:20000})
    await page.waitForFunction(() => !window.before, null, {timeout:20000})
    await ready()
    if (heavy.some(url => !/^veil-phone-[0-9a-f]+\.pck\.0$/.test(url)) || heavy.length>3) throw Error(`Downloaded again: ${heavy}`)
    const kept = await store('readonly','read')
    if (process.env.SHOW) console.log(kept.text.slice(0,400))
    const saved = JSON.parse(kept.text)
    if (!saved.data.path || saved.data.hero.stage!=='i:3') throw Error(`The game did not save: ${kept.text.slice(0,200)}`)
    const now = await page.evaluate(() => ({back:veilLost.back,days:veilLost.days(),report:veilLost.report()}))
    if (!now.back || now.days>1 || !/ \d+ MB, in -?\d+ -?\d+.*versione [0-9a-f]{6}/.test(now.report)) throw Error(JSON.stringify(now))
    if (process.env.SHOW) { console.log(now.report); await page.waitForTimeout(15000); await page.screenshot({path:process.env.SHOW,timeout:90000}) }
    await lose()
    await page.waitForSelector('#veil-lost button',{timeout:20000})
    if (process.env.SHOW) await page.screenshot({path:process.env.SHOW+'.2.png',timeout:90000})
    if (alerts.length) throw Error(`The engine still shows: ${alerts}`)
    console.log('PASS lost')
  } finally { await browser.close() }
})().catch(e => { console.error(e); process.exit(1) })
