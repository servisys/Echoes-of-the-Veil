// Takes the pictures of tests/look.gd from the Web export. See look.sh.
const { chromium } = require('playwright')
;(async () => {
  const [url,out] = process.argv.slice(2)
  const browser = await chromium.launch({args:['--enable-unsafe-swiftshader']})
  try {
    const page = await browser.newPage({viewport:{width:1280,height:720}})
    const errors = []
    page.on('pageerror', e => errors.push(e.message))
    page.on('console', m => { if (m.type()==='error' || /ERROR/.test(m.text())) errors.push(m.text()) })
    const start = Date.now()
    await page.goto(url)
    for (const shot of ['borgo','abbazia','archivio','scontro']) {
      await page.evaluate(s => { window.lookWant = s }, shot)
      await page.waitForFunction(s => window.lookDone?.shot===s, shot, {timeout:240000})
      await page.screenshot({path:`${out}/${shot}.png`,timeout:120000})
      // How long a frame takes with software drawing: good only to compare two
      // versions on the same machine.
      const pace = await page.evaluate(() => new Promise(done => { let n = 0; const t = performance.now(); const f = () => ++n>6 ? done((performance.now()-t)/6) : requestAnimationFrame(f); requestAnimationFrame(f) }))
      console.log(shot, await page.evaluate(() => window.lookDone.info), `frame_ms_software ${pace.toFixed(0)}`, `since_start_s ${((Date.now()-start)/1000).toFixed(0)}`)
    }
    if (errors.length) console.log('ERRORS\n'+[...new Set(errors)].slice(0,12).join('\n'))
  } finally { await browser.close() }
})()
