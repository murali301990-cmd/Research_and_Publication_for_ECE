// Bundles Electron main + the watcher/git server into one CJS file (no node_modules shipped in the exe).
import { build } from 'esbuild'

await build({
  entryPoints: ['electron/main.ts'],
  outfile: 'dist-electron/main.cjs',
  bundle: true,
  platform: 'node',
  format: 'cjs',
  target: 'node24',
  external: ['electron', 'bufferutil', 'utf-8-validate'],
  logLevel: 'info',
})
