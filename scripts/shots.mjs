// Full-page screenshots of gnoweb pages from a headless Chrome on CDP_PORT (default 9444).
// Start Chrome first (no window):
//   ~/.local/opt/google-chrome/chrome --headless=new --remote-debugging-port=9444 \
//     --user-data-dir=<scratch dir> --hide-scrollbars --force-color-profile=srgb about:blank &
// Usage: node shots.mjs <outdir> <name>=<url> [<name>=<url> ...]
import { writeFileSync, mkdirSync } from 'node:fs'
const port = process.env.CDP_PORT ?? '9444'
const [outdir, ...pairs] = process.argv.slice(2)
mkdirSync(outdir, { recursive: true })
const t = await (await fetch(`http://127.0.0.1:${port}/json/new?about:blank`, { method: 'PUT' })).json()
const ws = new WebSocket(t.webSocketDebuggerUrl)
await new Promise((r, j) => { ws.onopen = r; ws.onerror = j })
let id = 0; const pending = new Map(); const events = []
ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id) pending.get(d.id)?.(d); else events.push(d.method) }
const send = (method, params = {}) => new Promise((r) => { const i = ++id; pending.set(i, r); ws.send(JSON.stringify({ id: i, method, params })) })
const sleep = (ms) => new Promise((r) => setTimeout(r, ms))
await send('Page.enable')
await send('Emulation.setDeviceMetricsOverride', { width: 1280, height: 900, deviceScaleFactor: 1, mobile: false })
for (const pair of pairs) {
  const [name, url] = [pair.slice(0, pair.indexOf('=')), pair.slice(pair.indexOf('=') + 1)]
  events.length = 0
  await send('Page.navigate', { url })
  for (let i = 0; i < 60 && !events.includes('Page.loadEventFired'); i++) await sleep(250)
  await sleep(800)
  const m = await send('Page.getLayoutMetrics')
  const h = Math.min(Math.ceil(m.result.cssContentSize.height), 8000)
  const r = await send('Page.captureScreenshot', { format: 'png', captureBeyondViewport: true, clip: { x: 0, y: 0, width: 1280, height: h, scale: 1 } })
  writeFileSync(`${outdir}/${name}.png`, Buffer.from(r.result.data, 'base64'))
  console.log(`${name}.png  1280x${h}  ${url}`)
}
await fetch(`http://127.0.0.1:${port}/json/close/${t.id}`)
ws.close()
