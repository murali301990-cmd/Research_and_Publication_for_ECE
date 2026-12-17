# 1.2 Equalities, Inequalities, Arithmetic & Absolute Value (React + Vite + TS)

One shared, unit-tested solver (src/logic) and one shared model (src/state), many views (src/tabs).

    npm install
    npm test        # solver + negative-multiplication sign-flip tests
    npm run dev     # http://localhost:5173
    npm run build   # dist/ opens from any folder (relative paths, KaTeX bundled, no CDN)

Tabs are registered in src/tabs/registry.tsx. Built: 1 Number line, 2 Balance scale. Queued: 3-10.
