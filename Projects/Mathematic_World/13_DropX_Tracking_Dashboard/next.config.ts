import type { NextConfig } from "next";
import path from "node:path";

const nextConfig: NextConfig = {
  productionBrowserSourceMaps: false,
  // Self-contained server for the Electron wrapper (npm run build:exe)
  output: "standalone",
  outputFileTracingRoot: path.resolve(process.cwd()),
  serverExternalPackages: ["chokidar"],
  // Never trace build output or sources into the standalone server
  outputFileTracingExcludes: { "*": ["release/**", ".next/cache/**", "electron/**", "scripts/**", "*.md"] },
  agentRules: false, // do not write an AGENTS.md into the project on `next dev`
};

export default nextConfig;
