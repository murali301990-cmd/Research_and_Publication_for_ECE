import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { startServer } from './app.js'

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const root = process.env.WORKSPACE_ROOT ?? path.join(appDir, '..', '..', '..')
const watchDirs = process.env.WATCH_DIRS?.split(',').map((s) => s.trim()).filter(Boolean)

const srv = await startServer({
  root,
  port: Number(process.env.PORT ?? 4177),
  distDir: path.join(appDir, 'dist'),
  watchDirs,
  ideasLog: process.env.IDEAS_LOG,
})
console.log(`[tracking-dashboard] ${srv.url}  root=${path.resolve(root)}`)
console.log(`[tracking-dashboard] watching: ${srv.watchDirs.join(', ')}`)
console.log(`[tracking-dashboard] git: ${srv.gitRoot ?? 'no repository found (git features disabled)'}`)
