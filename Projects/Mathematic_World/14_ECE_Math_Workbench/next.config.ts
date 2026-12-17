import type { NextConfig } from "next";
import path from "node:path";

const nextConfig: NextConfig = {
  output: "standalone", // self-contained server, also what the optional Electron shell runs
  outputFileTracingRoot: path.resolve(process.cwd()),
  outputFileTracingExcludes: { "*": ["release/**", "Dist_Portable_Package/**", ".next/cache/**", "src/electron/**", "docs/**", "*.md"] },
  serverExternalPackages: ["chokidar"],
  productionBrowserSourceMaps: false,
};

export default nextConfig;
