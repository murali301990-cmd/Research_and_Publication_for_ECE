# Sandbox postMessage API

Every HTML sandbox served by the runner gets a one-line bridge script injected right after `<head>` (one line, so
error line numbers still match your file). Bare `.js` files run in a wrapper page with a full-size
`<canvas id="stage">`; `.svg` files are shown in a wrapper page.

## Sending telemetry (sandbox → runner)
```js
wb.report({
  title: "Ohm's law",
  params: { V: 12, R: 4.7, I: 12 / 4.7 },          // shown as a table
  equations: ["I = \\frac{V}{R}", "P = VI"],       // KaTeX display math
  steps: ["$I = 12 / 4.7$", "$I = 2.553\\,A$"],    // ordered list, inline $…$ math
  derivation: ["$V = IR$", "$I = V/R$"],           // optional: full derivation, shown under the steps
});
```
Call it on load, on every input change and on every animation frame: the bridge drops payloads identical to the
last one and sends changes at most ~15 times a second (the last change always arrives), so the dashboard stays at
60 fps. Each call replaces the previous panel content; the panel shows `telemetry active` while data arrives.
Guard it so the page also works when opened directly: `if (!window.wb?.report) return;`.

Layout: the runner shows the telemetry panel on the left and the simulation on the right (stacked on narrow
windows). After the first `wb.report` the bridge adds class `wb-embedded` to `<html>` and hides every element marked
`data-wb-panel` — put that attribute on the sandbox's own step-by-step / derivation panel, so it appears only once
(in the runner's panel) inside the dashboard and still shows when the page is opened on its own.
`npm run check:telemetry` fails on any HTML sandbox without a guarded `wb.report` that sends `params`, `equations`
and `steps`.

Under the hood the bridge posts `{ __wb: 1, type: "telemetry", title, params, equations, steps }` to `parent`.

## Semantic colours (`window.WB`)
The runner also injects the colour runtime generated from `src/lib/animation-colors.ts` (the same code is written to
`<project>/09_Interactive_Sandboxes/vendor/wb-colors.js` by `npm run colors:sync`, so load that file in `<head>` for
standalone use). Draw code reads every colour from it — `npm run check:colors` fails on `#hex`, `rgb()` or `hsl()`
inside a sandbox `<script>`, and checks WCAG AA (4.5:1) for every role on `bg` and `panel` of every preset plus
colour-blind separation (protan/deutan/tritan) of the role pairs that carry meaning.

| API | Use |
|---|---|
| `WB.c(role, alpha?)` | colour for a role; other roles fade while a legend pill is hovered/pinned |
| `WB.raw(key)` | role or surface colour without fading (`bg`, `panel`, `text`, `muted`, `accent`, `onAccent`, …) |
| `WB.mix(roleA, roleB, t)` / `WB.lerp(a, b, t)` | colour morph (e.g. coral→gold, cyan→coral) |
| `WB.grad(ctx,x0,y0,x1,y1,role)`, `WB.glow(ctx,role)`, `WB.noGlow(ctx)` | canvas gradient / glow |
| `WB.svgDefs()` | SVG `<defs>`: gradients `url(#wb-g-<role>)`, glow filters `url(#wb-glow-<role>)` |
| `WB.pulse(t, hz)`, `WB.dash(role)` | halo pulse 0..1; dash pattern for `negative` |
| `WB.legend(el)` / `WB.use([roles])` | legend pill bar on the stage; declare the roles active in the current step |
| `WB.setPreset(id)`, `WB.preset()`, `WB.onChange(fn)` | presets `luminous`, `phosphor`, `swiss` (also `?palette=`) |

## Messages the bridge sends
| `type` | Fields | Meaning |
|---|---|---|
| `ready` | — | bridge loaded |
| `telemetry` | `title?, params?, equations?, steps?` | from `wb.report` |
| `error` | `message, file?, line?, col?` | uncaught error, rejected promise, failed asset or CSP block |
| `clock` | `paused` | acknowledges Pause/Resume |
| `escape` | — | Esc pressed inside the sandbox (lets the runner leave fullscreen) |
| `find` | — | `Ctrl+K`, or `/` outside a text field (opens the finder). Not sent when the sandbox handles the key itself with `preventDefault()` |
| `palette` | `id, initial?` | palette in use (on start-up, or picked inside the sandbox) |
| `legend` | `roles` | roles active in the current step (the runner shows them as a colour key) |

## Control messages (runner → sandbox)
`{ __wbCtl: "pause" }` / `{ __wbCtl: "play" }`; `{ __wbCtl: "palette", id }` (runner palette switcher) and
`{ __wbCtl: "highlight", role }` (hover on the runner's colour key; `role: null` clears it); `{ __wbCtl: "zoom", z }`
(runner zoom buttons, 0.5–2.5; applied as CSS `zoom` on the sandbox page, answered with `{ type: "zoom", z }`);
`{ __wbCtl: "unload" }` (another sandbox was picked: the page pauses and goes to `about:blank`). Pause freezes `requestAnimationFrame` callbacks, `performance.now()`
and `setInterval` callbacks. `setTimeout` keeps running. Only messages from `parent` are accepted.

## Fallback
If a sandbox never calls `wb.report`, the panel shows the display equations written in its source (`$$…$$` or
`\[…\]`), else a short hint.

## Rules
- Offline only: CSP allows `'self'`, `data:` and `blob:`; CDN scripts/styles are blocked. Vendor libraries
  belong in `09_Interactive_Sandboxes/vendor/` and are loaded with relative paths.
- The sandbox runs on `http://sandbox.localhost:<port>` and cannot call the dashboard API.
