// Run against the single-threaded Web export on localhost with Playwright.
const { chromium } = require('playwright')
;(async () => {
  const browser = await chromium.launch({
    executablePath: process.env.CHROMIUM || '/usr/bin/chromium',
    args: ['--enable-unsafe-swiftshader']
  })
  try {
    const page = await browser.newPage({viewport:{width:480,height:240},hasTouch:true})
    const errors = []
    page.on('pageerror', e => errors.push(e.message))
    page.on('console', m => { if (m.type()==='error') errors.push(m.text()) })
    await page.addInitScript(() => {
      const proto = WebGL2RenderingContext.prototype
      let calls=0, triangles=0
      for (const key of ['drawArrays','drawElements','drawArraysInstanced','drawElementsInstanced']) {
        const original=proto[key]
        proto[key]=function(...args) {
          calls++
          if(args[0]===this.TRIANGLES) {
            const count=args[key.includes('Arrays')?2:1]
            triangles+=Math.floor(count/3)*(key.includes('Instanced')?args.at(-1):1)
          }
          return original.apply(this,args)
        }
      }
      window.samples=[]
      function frame() {
        if (!document.getElementById('status') && calls>10)
          window.samples.push({calls,triangles})
        calls=0
        triangles=0
        requestAnimationFrame(frame)
      }
      requestAnimationFrame(frame)
    })
    await page.goto(process.argv[2] || 'http://127.0.0.1:3174/')
    await page.waitForFunction(()=>window.samples.length>=6, null, {timeout:140000})
    console.log(JSON.stringify(await page.evaluate(()=>window.samples.slice(-5))))
    if(errors.length) throw Error(errors.join('\n'))
    if(process.argv[3]) await page.screenshot({path:process.argv[3],timeout:90000})
  } finally { await browser.close() }
})()
