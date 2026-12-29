// A page of the game at its own address asks for the heavy files of the VPS.
// usage: node tests/vps.cjs FOLDER_OF_THE_PAGE ADDRESS_OF_THE_MACHINE
const { chromium } = require('playwright')
const { readFileSync } = require('node:fs')
const GAME = 'https://echoes-prova.layertre.it'
;(async () => {
  const browser = await chromium.launch({ ...(process.env.CHROMIUM && { executablePath: process.env.CHROMIUM }),
    args: [`--host-resolver-rules=MAP echoes-prova-vps.layertre.it ${process.argv[3]}`,
      // The machine of the test is on this computer: no proxy, and no question about it.
      '--no-proxy-server', '--disable-features=LocalNetworkAccessChecks'], env: { ...process.env, HTTPS_PROXY: '', https_proxy: '', HTTP_PROXY: '', http_proxy: '' } })
  try {
    const html = readFileSync(`${process.argv[2]}/index.html`, 'utf8')
    const names = [...html.matchAll(/"(veil-[^"]+|index\.wasm)": "https/g)].map(m => m[1])
    if (names.length !== 3) throw Error(`Expected two parts and the wasm: ${names}`)
    const ask = async origin => {
      const page = await (await browser.newContext({ ignoreHTTPSErrors: true })).newPage()
      await page.route(`${origin}/**`, route => route.fulfill({ contentType: 'text/html', body: html }))
      await page.goto(`${origin}/`)
      return page.evaluate(async names => {
        try {
          let size = 0
          for (const name of names.filter(n => n !== 'index.wasm')) size += (await (await fetch(name)).arrayBuffer()).byteLength
          await WebAssembly.compileStreaming(fetch('index.wasm'))
          // A download that broke goes on from where it was, and a version that
          // is gone says so: the loading page needs to read both answers.
          const rest = await fetch(names[0],{ headers: { Range: 'bytes=1500000-' } })
          if (rest.status !== 206 || (await rest.arrayBuffer()).byteLength !== 500000) return `The rest of a part: ${rest.status}`
          const gone = await fetch(new URL('veil-0123456789abcdef.pck.0',rest.url).href)
          if (gone.status !== 404) return `A part that is gone: ${gone.status}`
          return size
        } catch (e) { return e.message }
      }, names)
    }
    const good = await ask(GAME)
    if (good !== 3000000) throw Error(`The page of the game got ${good}`)
    const other = await ask('https://altro.example')
    if (typeof other === 'number') throw Error('Another site can read the files')
    console.log('PASS page')
  } finally { await browser.close() }
})().catch(e => { console.error(e); process.exit(1) })
