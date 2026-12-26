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
      // The software drawing here cannot prepare shaders in the background, so
      // the part of desk.js that does would never run. Pretend that it can.
      const extension = proto.getExtension
      proto.getExtension = function(name) {
        return name==='KHR_parallel_shader_compile' ? {COMPLETION_STATUS_KHR:this.LINK_STATUS} : extension.call(this,name)
      }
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
    // desk.js leaves out the shaders that are never drawn: none may be missed.
    const desk = await page.evaluate(()=>window.veilDesk)
    // Those it prepares ahead must be the ones the engine then asks for: a new
    // engine or new lights may change their first lines.
    console.log(JSON.stringify(desk))
    if (!desk || !desk.idle || desk.wrong || desk.ready<40) throw new Error(`desk.js: ${JSON.stringify(desk)}`)
    if (process.env.CHECK_TOUCH_MENU === '1') {
      // Check the final composited canvas in a disposable touch browser.
      const { PNG } = require('pngjs')
      const capture = async () => PNG.sync.read(await page.screenshot({ timeout: 90000 }))
      const tap = async (x,y) => {
        await page.touchscreen.tap(x,y)
        const start = await page.evaluate(() => window.samples.length)
        await page.waitForFunction(n => window.samples.length >= n+3, start, {timeout: 90000})
        return capture()
      }
      const changed = (a,b) => {
        let pixels = 0
        for(let y=50;y<195;y++) for(let x=102;x<378;x++) {
          const i = (a.width*y+x)*4
          if(Math.abs(a.data[i+1]-b.data[i+1])>25) pixels++
        }
        return pixels/(145*276)
      }
      const scene = await capture()
      const menu = await tap(26,16)
      const restored = await tap(240,26)
      const open = changed(scene,menu), close = changed(scene,restored)
      console.log({open,close})
      if(open<.35 || close>.15) throw Error('Touch profile failed to open or close')
    }
    if(errors.length) throw Error(errors.join('\n'))
    if (process.env.CHECK_CHARACTER_MENU === '1') {
      const { PNG } = require('pngjs')
      const capture = async () => PNG.sync.read(await page.screenshot({timeout:90000}))
      const tap = async (x,y) => {
        await page.touchscreen.tap(x,y)
        const n = await page.evaluate(()=>window.samples.length)
        await page.waitForFunction(n=>window.samples.length>=n+4,n,{timeout:90000})
        return capture()
      }
      const difference = (a,b) => {
        let changed=0
        for(let y=53;y<210;y++) for(let x=90;x<390;x++) {
          const i=(y*a.width+x)*4
          if(Math.abs(a.data[i]-b.data[i])+Math.abs(a.data[i+1]-b.data[i+1])+Math.abs(a.data[i+2]-b.data[i+2])>45) changed++
        }
        return changed/(157*300)
      }
      await tap(26,38) // Diary.
      const character = await tap(240,48) // Character entry.
      const bag = await tap(223,26)
      const merchants = await tap(312,26)
      const dc=difference(character,bag), dm=difference(bag,merchants)
      console.log({characterToBag:dc,bagToMerchants:dm})
      if(dc<.035 || dm<.035) throw Error('Character touch tabs did not change')
      const valley = await tap(374,26)
      const diary = await tap(26,38)
      const ossuary = await tap(240,70)
      const returned = await tap(452,160)
      const entered=difference(diary,ossuary), left=difference(ossuary,returned)
      const restoredValley=difference(valley,returned)
      console.log({entered,left,restoredValley})
      if(entered<.25 || left<.3 || restoredValley>.21) throw Error('Ossuary entry or return failed')
    }
    if(errors.length) throw Error(errors.join('\n'))
    if(process.argv[3]) await page.screenshot({path:process.argv[3],timeout:90000})
  } finally { await browser.close() }
})()
