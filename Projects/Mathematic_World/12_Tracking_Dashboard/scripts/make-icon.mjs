// Generates build/icon.png (512x512) with no dependencies: dark rounded tile + cyan activity ring + pulse dot.
import { deflateSync } from 'node:zlib'
import { writeFileSync, mkdirSync } from 'node:fs'

const N = 512
const px = Buffer.alloc(N * N * 4)
const put = (x, y, r, g, b, a) => {
  const i = (y * N + x) * 4
  const k = a / 255
  px[i] = px[i] * (1 - k) + r * k
  px[i + 1] = px[i + 1] * (1 - k) + g * k
  px[i + 2] = px[i + 2] * (1 - k) + b * k
  px[i + 3] = Math.max(px[i + 3], a)
}
const aa = (d) => Math.max(0, Math.min(1, 0.5 - d)) // 1px antialias edge
for (let y = 0; y < N; y++)
  for (let x = 0; x < N; x++) {
    // rounded square
    const qx = Math.abs(x - N / 2) - (N / 2 - 70), qy = Math.abs(y - N / 2) - (N / 2 - 70)
    const dSq = Math.hypot(Math.max(qx, 0), Math.max(qy, 0)) + Math.min(Math.max(qx, qy), 0) - 70
    const a0 = aa(dSq) * 255
    if (a0 > 0) put(x, y, 15, 23, 42, a0)
    const r = Math.hypot(x - N / 2, y - N / 2)
    const ring = aa(Math.abs(r - 150) - 22) * 255
    if (ring > 0) put(x, y, 34, 211, 238, ring)
    const dot = aa(r - 58) * 255
    if (dot > 0) put(x, y, 251, 191, 36, dot)
  }
const raw = Buffer.alloc((N * 4 + 1) * N)
for (let y = 0; y < N; y++) {
  raw[y * (N * 4 + 1)] = 0
  px.copy(raw, y * (N * 4 + 1) + 1, y * N * 4, (y + 1) * N * 4)
}
const crcTable = Array.from({ length: 256 }, (_, n) => {
  let c = n
  for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1
  return c >>> 0
})
const crc = (b) => {
  let c = 0xffffffff
  for (const v of b) c = crcTable[(c ^ v) & 255] ^ (c >>> 8)
  return (c ^ 0xffffffff) >>> 0
}
const chunk = (type, data) => {
  const len = Buffer.alloc(4); len.writeUInt32BE(data.length)
  const td = Buffer.concat([Buffer.from(type), data])
  const c = Buffer.alloc(4); c.writeUInt32BE(crc(td))
  return Buffer.concat([len, td, c])
}
const ihdr = Buffer.alloc(13)
ihdr.writeUInt32BE(N, 0); ihdr.writeUInt32BE(N, 4); ihdr[8] = 8; ihdr[9] = 6
mkdirSync('build', { recursive: true })
writeFileSync('build/icon.png', Buffer.concat([
  Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
  chunk('IHDR', ihdr), chunk('IDAT', deflateSync(raw)), chunk('IEND', Buffer.alloc(0)),
]))
console.log('wrote build/icon.png')
